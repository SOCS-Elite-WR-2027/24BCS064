import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/app_notification.dart';
import '../../state/app_state.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({
    super.key,
    required this.appState,
  });

  final AppState appState;

  Future<void> _addReminder(BuildContext context) async {
    final titleCtrl = TextEditingController();
    final bodyCtrl = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add Inspection Reminder'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: 'Title *'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: bodyCtrl,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Reminder Details'),
            ),
          ],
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
    );
    if (saved == true && titleCtrl.text.trim().isNotEmpty) {
      await appState.addNotification(
        title: titleCtrl.text.trim(),
        body: bodyCtrl.text.trim().isEmpty
            ? 'Follow up on your scheduled vehicle inspection.'
            : bodyCtrl.text.trim(),
        type: NotificationType.reminder,
        inspectionId: appState.activeInspection?.id,
      );
    }
    titleCtrl.dispose();
    bodyCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final items = appState.notifications.reversed.toList();
        return Scaffold(
          appBar: AppBar(
            title: const Text('Notifications'),
            actions: [
              if (appState.unreadNotificationCount > 0)
                TextButton(
                  onPressed: appState.markAllNotificationsRead,
                  child: const Text(
                    'Mark All Read',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _addReminder(context),
            icon: const Icon(Icons.add_alert_outlined),
            label: const Text('Add Reminder'),
          ),
          body: items.isEmpty
              ? const Center(
                  child: Text('No alerts or inspection reminders yet.'),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final n = items[index];
                    final icon = switch (n.type) {
                      NotificationType.report => Icons.picture_as_pdf_outlined,
                      NotificationType.reminder => Icons.alarm_outlined,
                      NotificationType.alert => Icons.warning_amber_rounded,
                    };
                    return Card(
                      child: ListTile(
                        leading: Icon(
                          icon,
                          color: n.isRead ? AppColors.uninspected : AppColors.orange,
                        ),
                        title: Text(
                          n.title,
                          style: TextStyle(
                            fontWeight: n.isRead ? FontWeight.w500 : FontWeight.w700,
                          ),
                        ),
                        subtitle: Text(
                          '${n.body}\n${Formatters.formatDateIst(n.createdAt)}',
                        ),
                        isThreeLine: true,
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
