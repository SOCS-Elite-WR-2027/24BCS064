import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/disclaimer_banner.dart';
import '../../models/damage_observation.dart';
import '../../state/app_state.dart';

class AccidentDetectionScreen extends StatefulWidget {
  const AccidentDetectionScreen({
    super.key,
    required this.appState,
  });

  final AppState appState;

  @override
  State<AccidentDetectionScreen> createState() =>
      _AccidentDetectionScreenState();
}

class _AccidentDetectionScreenState extends State<AccidentDetectionScreen> {
  static const List<String> _commonIndicators = [
    'Repainted panel / colour mismatch',
    'Replaced body panel',
    'Dents or creases',
    'Welding marks on apron or pillars',
    'Uneven panel gaps',
    'Structural / chassis deformation',
  ];

  Future<void> _addObservation(String inspectionId) async {
    final labelCtrl = TextEditingController();
    final photoCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    var source = ObservationSource.confirmedInspection;
    var severity = 'Moderate';

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add Accident Finding'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<ObservationSource>(
                  value: source,
                  decoration: const InputDecoration(labelText: 'Finding Source'),
                  items: const [
                    DropdownMenuItem(
                      value: ObservationSource.confirmedInspection,
                      child: Text('Confirmed Inspection'),
                    ),
                    DropdownMenuItem(
                      value: ObservationSource.aiObservation,
                      child: Text('AI Observation (Needs Check)'),
                    ),
                  ],
                  onChanged: (v) {
                    if (v != null) setDialogState(() => source = v);
                  },
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    for (final preset in _commonIndicators)
                      ActionChip(
                        label: Text(preset, style: const TextStyle(fontSize: 11)),
                        onPressed: () => labelCtrl.text = preset,
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: labelCtrl,
                  decoration: const InputDecoration(labelText: 'Observation *'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: severity,
                  decoration: const InputDecoration(labelText: 'Severity'),
                  items: const [
                    DropdownMenuItem(value: 'Minor', child: Text('Minor')),
                    DropdownMenuItem(value: 'Moderate', child: Text('Moderate')),
                    DropdownMenuItem(value: 'Severe', child: Text('Severe')),
                  ],
                  onChanged: (v) {
                    if (v != null) setDialogState(() => severity = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: photoCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Photo Reference (optional)',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: notesCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Notes'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    if (saved == true && labelCtrl.text.trim().isNotEmpty) {
      await widget.appState.addDamageObservation(
        inspectionId,
        DamageObservation(
          id: 'dmg_${DateTime.now().microsecondsSinceEpoch}',
          source: source,
          label: labelCtrl.text.trim(),
          severity: severity,
          confidence: source == ObservationSource.aiObservation ? 0.65 : null,
          photoPath: photoCtrl.text.trim().isEmpty ? null : photoCtrl.text.trim(),
          notes: notesCtrl.text.trim(),
        ),
      );
    }

    labelCtrl.dispose();
    photoCtrl.dispose();
    notesCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final active = widget.appState.activeInspection;
        final confirmed = active?.damageObservations
                .where((o) => o.source == ObservationSource.confirmedInspection)
                .toList() ??
            const [];
        final aiObs = active?.damageObservations
                .where((o) => o.source == ObservationSource.aiObservation)
                .toList() ??
            const [];

        return Scaffold(
          appBar: AppBar(title: const Text('Accident Damage Detection')),
          floatingActionButton: active == null
              ? null
              : FloatingActionButton.extended(
                  onPressed: () => _addObservation(active.id),
                  icon: const Icon(Icons.add),
                  label: const Text('Log Finding'),
                ),
          body: active == null
              ? const Center(child: Text('Start a vehicle inspection first.'))
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                  children: [
                    const DisclaimerBanner(
                      message: AppConstants.hiddenDamageDisclaimer,
                      icon: Icons.warning_amber_rounded,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Confirmed Inspection Results (${confirmed.length})',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 8),
                    if (confirmed.isEmpty)
                      const Card(
                        child: ListTile(
                          title: Text('No confirmed accident findings logged yet.'),
                        ),
                      )
                    else
                      for (final o in confirmed) ...[
                        _ObservationCard(observation: o),
                        const SizedBox(height: 8),
                      ],
                    const SizedBox(height: 16),
                    Text(
                      'AI-Generated Observations (${aiObs.length})',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Unverified automated notes — always confirm physically before deciding.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 8),
                    if (aiObs.isEmpty)
                      const Card(
                        child: ListTile(
                          title: Text('No AI-generated observations logged yet.'),
                        ),
                      )
                    else
                      for (final o in aiObs) ...[
                        _ObservationCard(observation: o),
                        const SizedBox(height: 8),
                      ],
                  ],
                ),
        );
      },
    );
  }
}

class _ObservationCard extends StatelessWidget {
  const _ObservationCard({required this.observation});

  final DamageObservation observation;

  @override
  Widget build(BuildContext context) {
    final isAi = observation.source == ObservationSource.aiObservation;
    final badgeColor = isAi ? AppColors.attention : AppColors.damaged;
    return Card(
      child: ListTile(
        leading: Icon(
          isAi ? Icons.auto_awesome : Icons.verified_outlined,
          color: badgeColor,
        ),
        title: Text(
          observation.label,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          [
            'Severity: ${observation.severity}',
            if (isAi && observation.confidence != null)
              'Confidence: ${(observation.confidence! * 100).round()}%',
            if (observation.photoPath != null) 'Photo: ${observation.photoPath}',
            if (observation.notes.isNotEmpty) observation.notes,
          ].join(' • '),
        ),
      ),
    );
  }
}
