import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/brand_logo.dart';
import '../../core/widgets/disclaimer_banner.dart';
import '../../models/buying_recommendation.dart';
import '../../models/generated_report.dart';
import '../../models/inspection_record.dart';
import '../../services/reports/pdf_report_service.dart';
import '../../state/app_state.dart';

class ReportPreviewScreen extends StatelessWidget {
  const ReportPreviewScreen({
    super.key,
    required this.appState,
    required this.report,
    required this.inspection,
  });

  final AppState appState;
  final GeneratedReport report;
  final InspectionRecord inspection;

  @override
  Widget build(BuildContext context) {
    final pdfBytes = appState.getReportBytes(report.id);
    final summary = const LocalPdfReportService().buildPlainTextSummary(inspection);
    final verdictColor = switch (report.recommendation) {
      RecommendationVerdict.recommended => AppColors.good,
      RecommendationVerdict.buyOnlyAfterRepairs => AppColors.attention,
      RecommendationVerdict.avoidBuying => AppColors.damaged,
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('Report Preview'),
        actions: [
          IconButton(
            tooltip: 'Copy report text',
            icon: const Icon(Icons.copy_outlined),
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: summary));
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Report summary copied to clipboard.')),
              );
            },
          ),
          IconButton(
            tooltip: 'Delete report',
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              await appState.deleteReport(report.id);
              if (!context.mounted) return;
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const BrandLogo(size: 40, showSubtitle: true),
                  const SizedBox(height: 12),
                  Text(
                    inspection.vehicleLabel,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  Text(
                    'Report Date: ${Formatters.formatDateIst(report.generatedAt)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Chip(
                        label: Text('Score: ${report.summaryScore}/100'),
                      ),
                      const SizedBox(width: 8),
                      Chip(
                        backgroundColor: verdictColor.withValues(alpha: 0.16),
                        label: Text(
                          switch (report.recommendation) {
                            RecommendationVerdict.recommended => 'Recommended',
                            RecommendationVerdict.buyOnlyAfterRepairs =>
                              'Buy Only After Repairs',
                            RecommendationVerdict.avoidBuying => 'Avoid Buying',
                          },
                          style: TextStyle(
                            color: verdictColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'PDF file: ${report.pdfPath} (${pdfBytes?.length ?? 0} bytes)',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: SelectableText(
                summary,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const DisclaimerBanner(
            message: AppConstants.hiddenDamageDisclaimer,
            icon: Icons.warning_amber_rounded,
          ),
        ],
      ),
    );
  }
}
