import 'dart:convert';

import 'package:automobile/models/app_notification.dart';
import 'package:automobile/models/vehicle_info.dart';
import 'package:automobile/services/auth/auth_service.dart';
import 'package:automobile/services/storage/in_memory_db_repository.dart';
import 'package:automobile/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Generates valid PDF 1.4 bytes, creates report alert, and deletes report', () async {
    final appState = AppState(
      repository: InMemoryDbRepository(),
      authService: LocalAuthService(),
    );

    final inspection = await appState.createInspection(
      const VehicleInfo(
        id: 'v1',
        brand: 'Maruti',
        model: 'Swift',
        year: 2022,
        regNumber: 'MH12CD5678',
        vin: 'MA3EJKD1S00123456',
        fuelType: 'Petrol',
        transmission: 'Manual',
        odometerKm: 18500,
        sellerName: 'Priya',
        sellerPhone: '9876543210',
        askingPrice: 600000,
      ),
    );

    final report = await appState.generateReport(inspection.id);
    final bytes = appState.getReportBytes(report.id);
    expect(bytes, isNotNull);
    final pdfText = latin1.decode(bytes!);
    expect(pdfText, startsWith('%PDF-1.4\n'));
    expect(pdfText, contains('BuyRight Auto'));
    expect(pdfText, contains('xref'));
    expect(pdfText, contains('%%EOF'));

    expect(appState.reports.length, 1);
    expect(
      appState.notifications.any((n) => n.type == NotificationType.report),
      isTrue,
    );
    expect(appState.unreadNotificationCount, greaterThan(0));

    await appState.markAllNotificationsRead();
    expect(appState.unreadNotificationCount, 0);

    await appState.deleteReport(report.id);
    expect(appState.reports, isEmpty);
  });
}
