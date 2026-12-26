import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/disclaimer_banner.dart';
import '../../models/checklist_item.dart';
import '../../models/document_record.dart';
import '../../services/engines/odometer_analyzer.dart';
import '../../state/app_state.dart';

class VehicleHistoryScreen extends StatelessWidget {
  const VehicleHistoryScreen({
    super.key,
    required this.appState,
  });

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final active = appState.activeInspection;
        if (active == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Vehicle History Check')),
            body: const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Start a vehicle inspection to review odometer history, documents, and accident/flood indicators.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }

        final odoAnalysis = const OdometerAnalyzer().analyze(
          active.odometerEntries,
          manufacturingYear: active.vehicle?.year,
        );
        final floodIssues = active
            .itemsForCategory(InspectionCategory.flood)
            .where((i) => i.rating == ItemRating.damaged || i.rating == ItemRating.needsAttention)
            .length;
        final checkedDocs = active.documents
            .where((d) => d.officialStatus == VerificationStatus.manualChecked)
            .length;

        return Scaffold(
          appBar: AppBar(title: const Text('Vehicle History Check')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const DisclaimerBanner(
                message: AppConstants.officialVerificationUnavailable,
              ),
              const SizedBox(height: 14),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.directions_car_filled, color: AppColors.navy),
                  title: Text(
                    active.vehicleLabel,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    'Reg: ${active.vehicle?.regNumber ?? "N/A"} • VIN: ${active.vehicle?.vin.isEmpty ?? true ? "Not entered" : active.vehicle!.vin}',
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(
                        Icons.speed_outlined,
                        color: odoAnalysis.hasPotentialInconsistency
                            ? AppColors.damaged
                            : AppColors.good,
                      ),
                      title: const Text('Odometer Consistency'),
                      subtitle: Text(
                        odoAnalysis.hasPotentialInconsistency
                            ? '${odoAnalysis.warnings.length} potential pattern(s) flagged'
                            : 'No discrepancies in ${active.odometerEntries.length} recorded reading(s)',
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(
                        Icons.car_crash_outlined,
                        color: active.damageObservations.isNotEmpty
                            ? AppColors.attention
                            : AppColors.good,
                      ),
                      title: const Text('Accident Observations'),
                      subtitle: Text(
                        '${active.damageObservations.length} logged finding(s)',
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(
                        Icons.water_damage_outlined,
                        color: floodIssues > 0 ? AppColors.damaged : AppColors.good,
                      ),
                      title: const Text('Flood Indicators'),
                      subtitle: Text(
                        '$floodIssues flagged item(s) in flood damage checklist',
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.description_outlined),
                      title: const Text('Document Checklist'),
                      subtitle: Text(
                        '$checkedDocs of ${active.documents.length} manually reviewed (official API offline)',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
