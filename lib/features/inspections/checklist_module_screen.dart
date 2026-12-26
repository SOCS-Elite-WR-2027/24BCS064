import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/status_badge.dart';
import '../../models/checklist_item.dart';
import '../../state/app_state.dart';

class ChecklistModuleScreen extends StatelessWidget {
  const ChecklistModuleScreen({
    super.key,
    required this.appState,
    required this.inspectionId,
    required this.category,
    required this.title,
  });

  final AppState appState;
  final String inspectionId;
  final InspectionCategory category;
  final String title;

  Future<void> _editNotes(BuildContext context, ChecklistItem item) async {
    final controller = TextEditingController(text: item.notes);
    final saved = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(item.label),
        content: TextField(
          controller: controller,
          maxLines: 4,
          decoration: const InputDecoration(
            labelText: 'Inspection Notes',
            hintText: 'Describe defects, wear, or observations',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (saved != null) {
      await appState.updateChecklistItem(inspectionId, item.id, notes: saved.trim());
    }
  }

  Future<void> _attachPhotoRef(BuildContext context, ChecklistItem item) async {
    final controller = TextEditingController();
    final ref = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Attach Photo Reference'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Local Photo Label / Path',
            hintText: 'e.g. front_bumper_scratch.jpg',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(controller.text.trim()),
            child: const Text('Attach'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (ref != null && ref.isNotEmpty) {
      await appState.updateChecklistItem(
        inspectionId,
        item.id,
        photoPaths: [...item.photoPaths, ref],
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final record = appState.inspections
            .where((r) => r.id == inspectionId)
            .firstOrNull;
        final items = record?.itemsForCategory(category) ?? const <ChecklistItem>[];
        final completed = items
            .where((i) => i.rating != ItemRating.uninspected)
            .length;

        return Scaffold(
          appBar: AppBar(title: Text(title)),
          body: items.isEmpty
              ? const Center(child: Text('No checklist items found for this inspection.'))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$completed of ${items.length} items inspected',
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                            const SizedBox(height: 8),
                            LinearProgressIndicator(value: completed / items.length),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (final item in items) ...[
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      item.isCritical ? '${item.label} *' : item.label,
                                      style: const TextStyle(fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                  StatusBadge(rating: item.rating),
                                ],
                              ),
                              if (item.isCritical)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(
                                    'Safety / critical item',
                                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                          color: AppColors.damaged,
                                        ),
                                  ),
                                ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  for (final option in const [
                                    (ItemRating.good, 'Good', AppColors.good),
                                    (ItemRating.needsAttention, 'Needs Attention', AppColors.attention),
                                    (ItemRating.damaged, 'Damaged', AppColors.damaged),
                                  ])
                                    ChoiceChip(
                                      label: Text(option.$2),
                                      selected: item.rating == option.$1,
                                      selectedColor: option.$3.withValues(alpha: 0.2),
                                      onSelected: (_) {
                                        appState.updateChecklistItem(
                                          inspectionId,
                                          item.id,
                                          rating: option.$1,
                                        );
                                      },
                                    ),
                                ],
                              ),
                              if (item.notes.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Text(
                                  'Note: ${item.notes}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                              if (item.photoPaths.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: 6,
                                  children: [
                                    for (final path in item.photoPaths)
                                      Chip(
                                        avatar: const Icon(Icons.photo_outlined, size: 16),
                                        label: Text(path, style: const TextStyle(fontSize: 12)),
                                      ),
                                  ],
                                ),
                              ],
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  TextButton.icon(
                                    onPressed: () => _editNotes(context, item),
                                    icon: const Icon(Icons.note_add_outlined, size: 18),
                                    label: const Text('Notes'),
                                  ),
                                  TextButton.icon(
                                    onPressed: () => _attachPhotoRef(context, item),
                                    icon: const Icon(Icons.add_a_photo_outlined, size: 18),
                                    label: const Text('Photo Ref'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ],
                ),
        );
      },
    );
  }
}
