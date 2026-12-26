import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/disclaimer_banner.dart';
import '../../models/document_record.dart';
import '../../state/app_state.dart';

class DocumentVerificationScreen extends StatelessWidget {
  const DocumentVerificationScreen({
    super.key,
    required this.appState,
  });

  final AppState appState;

  Future<void> _editDocument(
    BuildContext context,
    String inspectionId,
    DocumentRecord doc,
  ) async {
    final fileCtrl = TextEditingController(text: doc.filePath ?? '');
    final numberCtrl = TextEditingController(text: doc.extractedFields['number'] ?? '');
    final notesCtrl = TextEditingController(text: doc.extractedFields['notes'] ?? '');
    var status = doc.officialStatus;

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(doc.type.displayName),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: fileCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Document Image / File Ref',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: numberCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Extracted ID / Policy Number (manual)',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: notesCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Expiry / Owner / Verification Notes',
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<VerificationStatus>(
                  value: status,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: const [
                    DropdownMenuItem(
                      value: VerificationStatus.unavailable,
                      child: Text('Official Verification Unavailable'),
                    ),
                    DropdownMenuItem(
                      value: VerificationStatus.unverified,
                      child: Text('Uploaded — Unverified'),
                    ),
                    DropdownMenuItem(
                      value: VerificationStatus.manualChecked,
                      child: Text('Manually Reviewed'),
                    ),
                  ],
                  onChanged: (v) {
                    if (v != null) setDialogState(() => status = v);
                  },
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
      final fields = <String, String>{
        if (numberCtrl.text.trim().isNotEmpty) 'number': numberCtrl.text.trim(),
        if (notesCtrl.text.trim().isNotEmpty) 'notes': notesCtrl.text.trim(),
      };
      await appState.updateDocumentRecord(
        inspectionId,
        doc.copyWith(
          filePath: fileCtrl.text.trim().isEmpty ? null : fileCtrl.text.trim(),
          extractedFields: fields,
          officialStatus: status,
        ),
      );
    }

    fileCtrl.dispose();
    numberCtrl.dispose();
    notesCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final active = appState.activeInspection;
        if (active == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Document Verification')),
            body: const Center(child: Text('Start a vehicle inspection first.')),
          );
        }

        return Scaffold(
          appBar: AppBar(title: const Text('Document Verification')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const DisclaimerBanner(
                message: AppConstants.officialVerificationUnavailable,
              ),
              const SizedBox(height: 10),
              const DisclaimerBanner(
                message:
                    'Sensitive documents (RC, Insurance, Ownership) stay private on device. Automatic OCR requires cloud/ML Kit integration; enter extracted fields manually in offline mode.',
                icon: Icons.lock_outline,
              ),
              const SizedBox(height: 16),
              for (final doc in active.documents) ...[
                Card(
                  child: ListTile(
                    leading: Icon(
                      doc.type.isSensitive
                          ? Icons.shield_outlined
                          : Icons.description_outlined,
                      color: doc.officialStatus == VerificationStatus.manualChecked
                          ? AppColors.good
                          : AppColors.attention,
                    ),
                    title: Text(
                      doc.type.displayName,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      [
                        switch (doc.officialStatus) {
                          VerificationStatus.manualChecked => 'Manually Reviewed',
                          VerificationStatus.unverified => 'Unverified',
                          VerificationStatus.unavailable =>
                            'Official lookup unavailable',
                        },
                        if (doc.filePath != null) 'File: ${doc.filePath}',
                        if (doc.extractedFields['number'] != null)
                          'Ref: ${doc.extractedFields['number']}',
                      ].join(' • '),
                    ),
                    trailing: const Icon(Icons.edit_outlined),
                    onTap: () => _editDocument(context, active.id, doc),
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
