import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../models/tyre_measurement.dart';
import '../../state/app_state.dart';

class TyreInspectionScreen extends StatelessWidget {
  const TyreInspectionScreen({
    super.key,
    required this.appState,
  });

  final AppState appState;

  Future<void> _editTyre(
    BuildContext context,
    String inspectionId,
    TyreMeasurement tyre,
  ) async {
    final treadCtrl =
        TextEditingController(text: tyre.treadMm?.toString() ?? '');
    final pressureCtrl =
        TextEditingController(text: tyre.pressurePsi?.toString() ?? '');
    final dotCtrl = TextEditingController(text: tyre.dotCode);
    var uneven = tyre.unevenWear;
    var cracks = tyre.cracks;

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(tyre.position.displayName),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: treadCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Tread Depth (mm)',
                    hintText: 'Legal minimum ~1.6 mm',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: pressureCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Tyre Pressure (PSI)'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: dotCtrl,
                  maxLength: 4,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'DOT Code (WWYY, e.g. 2423)',
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Uneven wear visible'),
                  value: uneven,
                  onChanged: (v) => setDialogState(() => uneven = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Cracks or sidewall damage'),
                  value: cracks,
                  onChanged: (v) => setDialogState(() => cracks = v),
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

    if (saved == true) {
      await appState.updateTyreMeasurement(
        inspectionId,
        tyre.copyWith(
          treadMm: double.tryParse(treadCtrl.text.trim()),
          pressurePsi: double.tryParse(pressureCtrl.text.trim()),
          dotCode: dotCtrl.text.trim(),
          unevenWear: uneven,
          cracks: cracks,
        ),
      );
    }

    treadCtrl.dispose();
    pressureCtrl.dispose();
    dotCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final active = appState.activeInspection;
        if (active == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Tyre Inspection')),
            body: const Center(child: Text('Start a vehicle inspection first.')),
          );
        }

        return Scaffold(
          appBar: AppBar(title: const Text('Tyre Inspection')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final tyre in active.tyres) ...[
                Builder(builder: (context) {
                  final recs = tyre.recommendations();
                  final hasIssue = recs.any(
                    (r) =>
                        r.contains('Critical') ||
                        r.contains('Low') ||
                        r.contains('Uneven') ||
                        r.contains('cracks') ||
                        r.contains('years old'),
                  );
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.tire_repair_outlined,
                                color: !tyre.isInspected
                                    ? AppColors.uninspected
                                    : hasIssue
                                        ? AppColors.damaged
                                        : AppColors.good,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  tyre.position.displayName,
                                  style: const TextStyle(fontWeight: FontWeight.w700),
                                ),
                              ),
                              TextButton(
                                onPressed: () => _editTyre(context, active.id, tyre),
                                child: const Text('Edit'),
                              ),
                            ],
                          ),
                          Text(
                            'Tread: ${tyre.treadMm ?? "-"} mm • Pressure: ${tyre.pressurePsi ?? "-"} PSI • DOT: ${tyre.dotCode.isEmpty ? "-" : tyre.dotCode}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 6),
                          for (final r in recs)
                            Text(
                              '• $r',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: hasIssue ? AppColors.damaged : null,
                                  ),
                            ),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 10),
              ],
            ],
          ),
        );
      },
    );
  }
}
