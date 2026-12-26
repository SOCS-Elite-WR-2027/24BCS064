import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../models/app_notification.dart';
import '../models/checklist_item.dart';
import '../models/damage_observation.dart';
import '../models/document_record.dart';
import '../models/generated_report.dart';
import '../models/inspection_record.dart';
import '../models/odometer_entry.dart';
import '../models/tyre_measurement.dart';
import '../models/user_account.dart';
import '../models/vehicle_info.dart';
import '../services/auth/auth_service.dart';
import '../services/engines/buying_recommendation_engine.dart';
import '../services/engines/health_score_engine.dart';
import '../services/engines/repair_cost_estimator.dart';
import '../services/reports/pdf_report_service.dart';
import '../services/storage/local_db_repository.dart';

class AppState extends ChangeNotifier {
  AppState({
    required this.repository,
    required this.authService,
    this.pdfReportService = const LocalPdfReportService(),
  });

  final LocalDbRepository repository;
  final AuthService authService;
  final PdfReportService pdfReportService;

  ThemeMode _themeMode = ThemeMode.system;
  bool _hasSeenOnboarding = false;
  UserAccount? _currentUser;
  List<InspectionRecord> _inspections = const [];
  List<GeneratedReport> _reports = const [];
  List<AppNotification> _notifications = const [];
  final Map<String, List<int>> _reportBytesById = {};
  String? _activeInspectionId;

  ThemeMode get themeMode => _themeMode;
  bool get hasSeenOnboarding => _hasSeenOnboarding;
  UserAccount? get currentUser => _currentUser;
  List<InspectionRecord> get inspections => _inspections;
  List<GeneratedReport> get reports => _reports;
  List<AppNotification> get notifications => _notifications;
  int get unreadNotificationCount => _notifications.where((n) => !n.isRead).length;

  List<int>? getReportBytes(String reportId) => _reportBytesById[reportId];

  Future<GeneratedReport> generateReport(String inspectionId) async {
    final target = _findInspection(inspectionId);
    if (target == null) {
      throw StateError('Inspection not found: $inspectionId');
    }
    final bytes = await pdfReportService.buildReportBytes(target);
    final score = const HealthScoreEngine().calculateForRecord(target);
    final estimate = const RepairCostEstimator().estimateForRecord(target);
    final rec = const BuyingRecommendationEngine().evaluate(
      score,
      estimate: estimate,
      askingPrice: target.vehicle?.askingPrice,
    );
    final now = DateTime.now();
    final id = 'rep_${now.microsecondsSinceEpoch}';
    final report = GeneratedReport(
      id: id,
      inspectionId: inspectionId,
      generatedAt: now,
      pdfPath: 'buyright_${target.id}.pdf',
      summaryScore: score.overallScore,
      recommendation: rec.verdict,
    );
    _reportBytesById[id] = bytes;
    await repository.saveReport(report);
    _reports = await repository.getReports();
    await _addNotification(
      title: 'Report Ready',
      body: 'PDF inspection report generated for ${target.vehicleLabel}.',
      type: NotificationType.report,
      inspectionId: inspectionId,
    );
    notifyListeners();
    return report;
  }

  Future<void> deleteReport(String reportId) async {
    _reportBytesById.remove(reportId);
    await repository.deleteReport(reportId);
    _reports = await repository.getReports();
    notifyListeners();
  }

  InspectionRecord? get activeInspection {
    if (_inspections.isEmpty) return null;
    if (_activeInspectionId == null) return _inspections.first;
    for (final record in _inspections) {
      if (record.id == _activeInspectionId) return record;
    }
    return _inspections.first;
  }

  void selectInspection(String id) {
    _activeInspectionId = id;
    notifyListeners();
  }

  Future<InspectionRecord> createInspection(VehicleInfo vehicle) async {
    final now = DateTime.now();
    final id = 'insp_${now.microsecondsSinceEpoch}';
    final record = InspectionRecord(
      id: id,
      userId: _currentUser?.id ?? 'guest',
      vehicleId: vehicle.id,
      vehicleLabel: '${vehicle.year} ${vehicle.brand} ${vehicle.model}'.trim(),
      status: InspectionStatus.draft,
      createdAt: now,
      updatedAt: now,
      vehicle: vehicle,
      checklistItems: AppConstants.buildDefaultChecklist(),
      odometerEntries: [
        OdometerEntry(
          id: 'odo_${now.microsecondsSinceEpoch}',
          recordedDate: now,
          odometerKm: vehicle.odometerKm,
          source: OdometerSource.dashboard,
          notes: 'Initial reading from Vehicle Information Form',
        ),
      ],
      documents: AppConstants.buildDefaultDocuments(),
      tyres: AppConstants.buildDefaultTyres(),
    );
    await repository.saveInspection(record);
    _inspections = await repository.getInspections();
    _activeInspectionId = id;
    await _addNotification(
      title: 'Inspection Started',
      body: 'Draft created for ${record.vehicleLabel}.',
      type: NotificationType.reminder,
      inspectionId: id,
    );
    notifyListeners();
    return record;
  }

  Future<void> updateChecklistItem(
    String inspectionId,
    String itemId, {
    ItemRating? rating,
    String? notes,
    List<String>? photoPaths,
  }) async {
    final target = _findInspection(inspectionId);
    if (target == null) return;
    final nextItems = target.checklistItems.map((item) {
      if (item.id != itemId) return item;
      return item.copyWith(
        rating: rating,
        notes: notes,
        photoPaths: photoPaths,
      );
    }).toList();
    await _saveUpdated(
      target.copyWith(checklistItems: nextItems, updatedAt: DateTime.now()),
    );
  }

  Future<void> addDamageObservation(
    String inspectionId,
    DamageObservation observation,
  ) async {
    final target = _findInspection(inspectionId);
    if (target == null) return;
    await _saveUpdated(
      target.copyWith(
        damageObservations: [...target.damageObservations, observation],
        updatedAt: DateTime.now(),
      ),
    );
  }

  Future<void> addOdometerEntry(
    String inspectionId,
    OdometerEntry entry,
  ) async {
    final target = _findInspection(inspectionId);
    if (target == null) return;
    await _saveUpdated(
      target.copyWith(
        odometerEntries: [...target.odometerEntries, entry],
        updatedAt: DateTime.now(),
      ),
    );
  }

  Future<void> updateDocumentRecord(
    String inspectionId,
    DocumentRecord updatedDoc,
  ) async {
    final target = _findInspection(inspectionId);
    if (target == null) return;
    final nextDocs = target.documents
        .map((d) => d.id == updatedDoc.id ? updatedDoc : d)
        .toList();
    await _saveUpdated(
      target.copyWith(documents: nextDocs, updatedAt: DateTime.now()),
    );
  }

  Future<void> updateTyreMeasurement(
    String inspectionId,
    TyreMeasurement updatedTyre,
  ) async {
    final target = _findInspection(inspectionId);
    if (target == null) return;
    final nextTyres = target.tyres
        .map((t) => t.position == updatedTyre.position ? updatedTyre : t)
        .toList();
    await _saveUpdated(
      target.copyWith(tyres: nextTyres, updatedAt: DateTime.now()),
    );
  }

  Future<void> deleteInspection(String id) async {
    await repository.deleteInspection(id);
    _inspections = await repository.getInspections();
    if (_activeInspectionId == id) {
      _activeInspectionId = _inspections.isEmpty ? null : _inspections.first.id;
    }
    notifyListeners();
  }

  Future<void> markAllNotificationsRead() async {
    for (final n in _notifications.where((item) => !item.isRead)) {
      await repository.saveNotification(
        AppNotification(
          id: n.id,
          title: n.title,
          body: n.body,
          createdAt: n.createdAt,
          type: n.type,
          isRead: true,
          inspectionId: n.inspectionId,
        ),
      );
    }
    _notifications = await repository.getNotifications();
    notifyListeners();
  }

  Future<void> addNotification({
    required String title,
    required String body,
    required NotificationType type,
    String? inspectionId,
  }) async {
    await _addNotification(
      title: title,
      body: body,
      type: type,
      inspectionId: inspectionId,
    );
    notifyListeners();
  }

  Future<void> _addNotification({
    required String title,
    required String body,
    required NotificationType type,
    String? inspectionId,
  }) async {
    final now = DateTime.now();
    await repository.saveNotification(
      AppNotification(
        id: 'notif_${now.microsecondsSinceEpoch}',
        title: title,
        body: body,
        createdAt: now,
        type: type,
        inspectionId: inspectionId,
      ),
    );
    _notifications = await repository.getNotifications();
  }

  InspectionRecord? _findInspection(String id) {
    for (final record in _inspections) {
      if (record.id == id) return record;
    }
    return null;
  }

  Future<void> _saveUpdated(InspectionRecord updated) async {
    await repository.saveInspection(updated);
    _inspections = await repository.getInspections();
    notifyListeners();
  }

  void completeOnboarding() {
    _hasSeenOnboarding = true;
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
  }

  Future<void> refreshData() async {
    _inspections = await repository.getInspections();
    _reports = await repository.getReports();
    _notifications = await repository.getNotifications();
    notifyListeners();
  }

  Future<String> registerAccount({
    required String name,
    required String email,
    required String mobile,
    required String password,
  }) async {
    _currentUser = await authService.register(
      name: name,
      email: email,
      mobile: mobile,
      password: password,
    );
    final otp = await authService.issueLocalOtp(email);
    notifyListeners();
    return otp;
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    _currentUser = await authService.signIn(email: email, password: password);
    notifyListeners();
  }

  Future<void> signInWithGoogle() async {
    _currentUser = await authService.signInWithGoogle();
    notifyListeners();
  }

  Future<void> verifyOtp({
    required String email,
    required String code,
  }) async {
    _currentUser = await authService.verifyOtp(email: email, code: code);
    notifyListeners();
  }

  Future<String> resendOtp(String email) => authService.issueLocalOtp(email);

  Future<String> requestPasswordReset(String email) =>
      authService.requestPasswordReset(email);

  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    await authService.resetPassword(
      email: email,
      code: code,
      newPassword: newPassword,
    );
    _currentUser = await authService.getCurrentUser();
    notifyListeners();
  }

  Future<void> updateProfile({
    required String name,
    required String mobile,
  }) async {
    _currentUser = await authService.updateProfile(name: name, mobile: mobile);
    notifyListeners();
  }

  Future<void> signOut() async {
    await authService.signOut();
    _currentUser = null;
    notifyListeners();
  }
}
