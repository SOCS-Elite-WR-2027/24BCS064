import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/disclaimer_banner.dart';
import '../../models/odometer_entry.dart';
import '../../services/engines/odometer_analyzer.dart';
import '../../state/app_state.dart';

class OdometerCheckScreen extends StatefulWidget {
  const OdometerCheckScreen({
    super.key,
    required this.appState,
  });

  final AppState appState;

  @override
  State<OdometerCheckScreen> createState() => _OdometerCheckScreenState();
}

class _OdometerCheckScreenState extends State<OdometerCheckScreen> {
  final OdometerAnalyzer _analyzer = const OdometerAnalyzer();

  Future<void> _addEntry(String inspectionId) async {
    final kmCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    var source = OdometerSource.serviceRecord;
    var selectedDate = DateTime.now();

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add Odometer Reading'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: kmCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Odometer (km) *'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<OdometerSource>(
                  value: source,
                  decoration: const InputDecoration(labelText: 'Record Source'),
                  items: const [
                    DropdownMenuItem(
                      value: OdometerSource.dashboard,
                      child: Text('Dashboard'),
                    ),
                    DropdownMenuItem(
                      value: OdometerSource.serviceRecord,
                      child: Text('Service Record'),
                    ),
                    DropdownMenuItem(
                      value: OdometerSource.puc,
                      child: Text('PUC Certificate'),
                    ),
                  ],
                  onChanged: (v) {
                    if (v != null) setDialogState(() => source = v);
                  },
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime(1990),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) {
                      setDialogState(() => selectedDate = picked);
                    }
                  },
                  icon: const Icon(Icons.calendar_today_outlined, size: 18),
                  label: Text(
                    'Date: ${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: notesCtrl,
                  decoration: const InputDecoration(labelText: 'Invoice / Notes'),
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

    final km = int.tryParse(kmCtrl.text.trim());
    if (saved == true && km != null && km >= 0) {
      await widget.appState.addOdometerEntry(
        inspectionId,
        OdometerEntry(
          id: 'odo_${DateTime.now().microsecondsSinceEpoch}',
          recordedDate: selectedDate,
          odometerKm: km,
          source: source,
          notes: notesCtrl.text.trim(),
        ),
      );
    }

    kmCtrl.dispose();
    notesCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final active = widget.appState.activeInspection;
        if (active == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Odometer Check')),
            body: const Center(child: Text('Start a vehicle inspection first.')),
          );
        }

        final analysis = _analyzer.analyze(
          active.odometerEntries,
          manufacturingYear: active.vehicle?.year,
        );
        final sorted = [...active.odometerEntries]
          ..sort((a, b) => a.recordedDate.compareTo(b.recordedDate));

        return Scaffold(
          appBar: AppBar(title: const Text('Odometer Consistency Check')),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _addEntry(active.id),
            icon: const Icon(Icons.add),
            label: const Text('Add Reading'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
            children: [
              DisclaimerBanner(
                message: analysis.cautionNote,
                icon: Icons.info_outline,
              ),
              const SizedBox(height: 14),
              Card(
                color: (analysis.hasPotentialInconsistency
                        ? AppColors.damaged
                        : AppColors.good)
                    .withValues(alpha: 0.1),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        analysis.hasPotentialInconsistency
                            ? 'Suspicious Patterns Flagged (${analysis.warnings.length})'
                            : 'No Inconsistencies Found in Recorded Entries',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: analysis.hasPotentialInconsistency
                                  ? AppColors.damaged
                                  : AppColors.good,
                            ),
                      ),
                      for (final warning in analysis.warnings) ...[
                        const SizedBox(height: 6),
                        Text('• $warning'),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Recorded History (${sorted.length})',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 8),
              for (final entry in sorted) ...[
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.speed_outlined),
                    title: Text(
                      Formatters.formatKm(entry.odometerKm),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      '${entry.source.name} • ${entry.recordedDate.year}-${entry.recordedDate.month.toString().padLeft(2, '0')}-${entry.recordedDate.day.toString().padLeft(2, '0')}${entry.notes.isNotEmpty ? " • ${entry.notes}" : ""}',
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
