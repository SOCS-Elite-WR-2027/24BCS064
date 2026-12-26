import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/disclaimer_banner.dart';
import '../../models/damage_observation.dart';
import '../../services/ai/damage_analysis_service.dart';
import '../../state/app_state.dart';

class AiDamageScreen extends StatefulWidget {
  const AiDamageScreen({
    super.key,
    required this.appState,
  });

  final AppState appState;

  @override
  State<AiDamageScreen> createState() => _AiDamageScreenState();
}

class _AiDamageScreenState extends State<AiDamageScreen> {
  final DamageAnalysisService _service = LocalDamageAnalysisService();
  final _photoCtrl = TextEditingController();
  bool _analyzing = false;
  String? _statusMessage;

  static const List<String> _damageLabels = [
    'Visible dent',
    'Surface scratch',
    'Rust spot',
    'Paint shade mismatch',
    'Broken lamp / trim',
  ];

  @override
  void dispose() {
    _photoCtrl.dispose();
    super.dispose();
  }

  Future<void> _runAnalysis(String inspectionId) async {
    final photoRef = _photoCtrl.text.trim();
    if (photoRef.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a vehicle photo label or file path first.')),
      );
      return;
    }
    setState(() {
      _analyzing = true;
      _statusMessage = null;
    });
    final results = await _service.analyzeImage(photoRef);
    if (!mounted) return;
    setState(() {
      _analyzing = false;
      _statusMessage = results.isEmpty
          ? 'No cloud vision model is configured in offline mode. No automated findings were fabricated — log suspected visible observations manually below for review.'
          : 'Logged ${results.length} automated observation(s).';
    });
    for (final obs in results) {
      await widget.appState.addDamageObservation(inspectionId, obs);
    }
  }

  Future<void> _logManualObservation(String inspectionId, String label) async {
    await widget.appState.addDamageObservation(
      inspectionId,
      DamageObservation(
        id: 'ai_${DateTime.now().microsecondsSinceEpoch}',
        source: ObservationSource.aiObservation,
        label: label,
        severity: 'Moderate',
        confidence: 0.60,
        photoPath: _photoCtrl.text.trim().isEmpty ? null : _photoCtrl.text.trim(),
        notes: 'Logged as suspected photo observation — confirm physically.',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final active = widget.appState.activeInspection;
        final observations = active?.damageObservations
                .where((o) => o.source == ObservationSource.aiObservation)
                .toList() ??
            const [];

        return Scaffold(
          appBar: AppBar(title: const Text('AI Image Damage Detection')),
          body: active == null
              ? const Center(child: Text('Start a vehicle inspection first.'))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    const DisclaimerBanner(
                      message: AppConstants.hiddenDamageDisclaimer,
                      icon: Icons.warning_amber_rounded,
                    ),
                    const SizedBox(height: 10),
                    const DisclaimerBanner(
                      message:
                          'Offline mode: cloud AI image inference is not connected. Attach a photo reference to run the analysis adapter or log suspected visual damage for confirmation.',
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _photoCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Vehicle Photo Path / Label',
                        hintText: 'e.g. rear_quarter_panel.jpg',
                        prefixIcon: Icon(Icons.add_a_photo_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: _analyzing ? null : () => _runAnalysis(active.id),
                      icon: const Icon(Icons.auto_awesome),
                      label: Text(_analyzing ? 'Checking...' : 'Analyze Photo'),
                    ),
                    if (_statusMessage != null) ...[
                      const SizedBox(height: 12),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text(_statusMessage!),
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    Text(
                      'Quick Log Visual Observation (Unconfirmed)',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final label in _damageLabels)
                          ActionChip(
                            label: Text(label),
                            onPressed: () => _logManualObservation(active.id, label),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Logged AI Observations (${observations.length})',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 8),
                    if (observations.isEmpty)
                      const Card(
                        child: ListTile(
                          title: Text('No unconfirmed observations logged yet.'),
                        ),
                      )
                    else
                      for (final o in observations) ...[
                        Card(
                          child: ListTile(
                            leading: const Icon(Icons.auto_awesome, color: AppColors.attention),
                            title: Text(o.label, style: const TextStyle(fontWeight: FontWeight.w600)),
                            subtitle: Text(
                              '${o.severity}${o.confidence != null ? " • Confidence: ${(o.confidence! * 100).round()}%" : ""}${o.photoPath != null ? " • ${o.photoPath}" : ""}',
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                  ],
                ),
        );
      },
    );
  }
}
