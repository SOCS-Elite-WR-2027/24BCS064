import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/buying_recommendation.dart';
import '../../state/app_state.dart';
import 'report_preview_screen.dart';

class ReportsListScreen extends StatelessWidget {
  const ReportsListScreen({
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
        final reports = appState.reports;

        return Scaffold(
          appBar: AppBar(title: const Text('Inspection Reports')),
          floatingActionButton: active == null
              ? null
              : FloatingActionButton.extended(
                  onPressed: () async {
                    final report = await appState.generateReport(active.id);
                    if (!context.mounted) return;
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ReportPreviewScreen(
                          appState: appState,
                          report: report,
                          inspection: active,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.picture_as_pdf_outlined),
                  label: const Text('Generate PDF'),
                ),
          body: reports.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      active == null
                          ? 'Start a vehicle inspection first to generate a PDF report.'
                          : 'No reports generated yet. Tap Generate PDF for ${active.vehicleLabel}.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                  itemCount: reports.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final report = reports[index];
                    final inspection = appState.inspections
                        .where((i) => i.id == report.inspectionId)
                        .firstOrNull;
                    final verdict = switch (report.recommendation) {
                      RecommendationVerdict.recommended => 'Recommended',
                      RecommendationVerdict.buyOnlyAfterRepairs => 'Repair First',
                      RecommendationVerdict.avoidBuying => 'Avoid Buying',
                    };
                    return Card(
                      child: ListTile(
                        leading: const Icon(
                          Icons.picture_as_pdf_outlined,
                          color: AppColors.orange,
                        ),
                        title: Text(
                          inspection?.vehicleLabel ?? report.pdfPath,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          'Score ${report.summaryScore}/100 • $verdict • ${Formatters.formatDateIst(report.generatedAt)}',
                        ),
                        trailing: IconButton(
                          tooltip: 'Delete report',
                          icon: const Icon(Icons.delete_outline, color: AppColors.damaged),
                          onPressed: () => appState.deleteReport(report.id),
                        ),
                        onTap: inspection == null
                            ? null
                            : () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => ReportPreviewScreen(
                                      appState: appState,
                                      report: report,
                                      inspection: inspection,
                                    ),
                                  ),
                                ),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
