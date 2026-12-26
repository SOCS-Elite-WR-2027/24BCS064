import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../state/app_state.dart';
import 'inspection_hub_screen.dart';
import 'vehicle_form_screen.dart';

class MyInspectionsScreen extends StatefulWidget {
  const MyInspectionsScreen({
    super.key,
    required this.appState,
  });

  final AppState appState;

  @override
  State<MyInspectionsScreen> createState() => _MyInspectionsScreenState();
}

class _MyInspectionsScreenState extends State<MyInspectionsScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final filtered = widget.appState.inspections.where((record) {
          if (_query.isEmpty) return true;
          final q = _query.toLowerCase();
          return record.vehicleLabel.toLowerCase().contains(q) ||
              (record.vehicle?.regNumber.toLowerCase().contains(q) ?? false);
        }).toList();

        return Scaffold(
          appBar: AppBar(title: const Text('My Inspections')),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => VehicleFormScreen(appState: widget.appState),
              ),
            ),
            icon: const Icon(Icons.add),
            label: const Text('New Inspection'),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  decoration: const InputDecoration(
                    labelText: 'Search by make, model, or reg number',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (value) => setState(() => _query = value.trim()),
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? const Center(
                        child: Text('No inspections match yet. Tap New Inspection to start.'),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final record = filtered[index];
                          final pct = (record.calculatedCompletion * 100).round();
                          return Card(
                            child: ListTile(
                              title: Text(
                                record.vehicleLabel,
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                              subtitle: Text(
                                '${record.vehicle?.regNumber ?? "N/A"} • $pct% done • ${Formatters.formatDateIst(record.updatedAt)}',
                              ),
                              trailing: IconButton(
                                tooltip: 'Delete inspection',
                                icon: const Icon(Icons.delete_outline, color: AppColors.damaged),
                                onPressed: () => widget.appState.deleteInspection(record.id),
                              ),
                              onTap: () {
                                widget.appState.selectInspection(record.id);
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        InspectionHubScreen(appState: widget.appState),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
