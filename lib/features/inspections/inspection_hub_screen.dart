import 'package:flutter/material.dart';

import '../../core/widgets/progress_card.dart';
import '../../models/checklist_item.dart';
import '../../state/app_state.dart';
import 'accident_detection_screen.dart';
import 'checklist_module_screen.dart';
import 'document_verification_screen.dart';
import 'odometer_check_screen.dart';
import 'tyre_inspection_screen.dart';
import 'vehicle_form_screen.dart';
import '../smart/ai_damage_screen.dart';
import '../smart/health_score_screen.dart';
import '../smart/recommendation_screen.dart';

class InspectionHubScreen extends StatelessWidget {
  const InspectionHubScreen({
    super.key,
    required this.appState,
  });

  final AppState appState;

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final active = appState.activeInspection;
        return Scaffold(
          appBar: AppBar(title: const Text('Inspection Hub')),
          body: active == null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.directions_car_outlined, size: 64),
                        const SizedBox(height: 12),
                        Text(
                          'No active inspection yet',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Create a vehicle profile first to start exterior, interior, engine, and mechanical checks.',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: () =>
                              _open(context, VehicleFormScreen(appState: appState)),
                          icon: const Icon(Icons.add),
                          label: const Text('Start New Vehicle Inspection'),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    ProgressCard(
                      title: active.vehicleLabel,
                      subtitle:
                          'Overall completion (${active.status.name.toUpperCase()})',
                      progress: active.calculatedCompletion,
                      icon: Icons.directions_car_filled,
                    ),
                    const SizedBox(height: 12),
                    for (final entry in const [
                      (InspectionCategory.exterior, Icons.directions_car_outlined),
                      (InspectionCategory.interior, Icons.event_seat_outlined),
                      (InspectionCategory.engine, Icons.engineering_outlined),
                      (InspectionCategory.mechanical, Icons.build_circle_outlined),
                      (InspectionCategory.flood, Icons.water_damage_outlined),
                    ]) ...[
                      ProgressCard(
                        title: entry.$1.displayName,
                        subtitle:
                            '${active.itemsForCategory(entry.$1).length} inspection points',
                        progress: active.categoryCompletion(entry.$1),
                        icon: entry.$2,
                        onTap: () => _open(
                          context,
                          ChecklistModuleScreen(
                            appState: appState,
                            inspectionId: active.id,
                            category: entry.$1,
                            title: entry.$1.displayName,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      'Specialized Checks',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Card(
                      child: Column(
                        children: [
                          ListTile(
                            leading: const Icon(Icons.car_crash_outlined),
                            title: const Text('Accident Damage Detection'),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => _open(
                              context,
                              AccidentDetectionScreen(appState: appState),
                            ),
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: const Icon(Icons.speed_outlined),
                            title: const Text('Odometer Consistency Check'),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => _open(
                              context,
                              OdometerCheckScreen(appState: appState),
                            ),
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: const Icon(Icons.description_outlined),
                            title: const Text('Document Verification'),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => _open(
                              context,
                              DocumentVerificationScreen(appState: appState),
                            ),
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: const Icon(Icons.tire_repair_outlined),
                            title: const Text('Tyre Inspection'),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => _open(
                              context,
                              TyreInspectionScreen(appState: appState),
                            ),
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: const Icon(Icons.auto_awesome_outlined),
                            title: const Text('AI Image Damage Detection'),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => _open(
                              context,
                              AiDamageScreen(appState: appState),
                            ),
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: const Icon(Icons.analytics_outlined),
                            title: const Text('Health Score & Repair Cost'),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => _open(
                              context,
                              HealthScoreScreen(appState: appState),
                            ),
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: const Icon(Icons.verified_outlined),
                            title: const Text('Buying Recommendation'),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => _open(
                              context,
                              RecommendationScreen(appState: appState),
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
