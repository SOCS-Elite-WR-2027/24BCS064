import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/disclaimer_banner.dart';
import '../../models/health_score.dart';
import '../../services/engines/health_score_engine.dart';
import '../../services/engines/repair_cost_estimator.dart';
import '../../state/app_state.dart';

class HealthScoreScreen extends StatefulWidget {
  const HealthScoreScreen({
    super.key,
    required this.appState,
  });

  final AppState appState;

  @override
  State<HealthScoreScreen> createState() => _HealthScoreScreenState();
}

class _HealthScoreScreenState extends State<HealthScoreScreen> {
  String _locationTier = 'Metro';

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final active = widget.appState.activeInspection;
        if (active == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Health Score & Repair Cost')),
            body: const Center(child: Text('Start a vehicle inspection first.')),
          );
        }

        final score = const HealthScoreEngine().calculateForRecord(active);
        final estimate = const RepairCostEstimator().estimateForRecord(
          active,
          locationTier: _locationTier,
        );
        final riskColor = switch (score.riskLevel) {
          RiskLevel.low => AppColors.good,
          RiskLevel.moderate => AppColors.attention,
          RiskLevel.high || RiskLevel.critical => AppColors.damaged,
        };

        return Scaffold(
          appBar: AppBar(title: const Text('Health Score & Repair Cost')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        '${score.overallScore} / 100',
                        style: Theme.of(context).textTheme.displaySmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: riskColor,
                            ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Risk Level: ${score.riskLevel.name.toUpperCase()}',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: riskColor,
                        ),
                      ),
                      if (score.missingItemCount > 0) ...[
                        const SizedBox(height: 8),
                        Text(
                          '${score.missingItemCount} uninspected/unverified item(s) — NOT counted as passed.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Category Scores',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      for (final entry in score.categoryScores.entries) ...[
                        Row(
                          children: [
                            Expanded(child: Text(entry.key)),
                            Text(
                              '${entry.value}/100',
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        LinearProgressIndicator(value: entry.value / 100),
                        const SizedBox(height: 10),
                      ],
                    ],
                  ),
                ),
              ),
              if (score.criticalIssues.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  'Critical Issues (${score.criticalIssues.length})',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.damaged,
                      ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final issue in score.criticalIssues)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Text('• $issue'),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Estimated Repair Cost',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                  DropdownButton<String>(
                    value: _locationTier,
                    items: const [
                      DropdownMenuItem(value: 'Metro', child: Text('Metro')),
                      DropdownMenuItem(value: 'Tier 2', child: Text('Tier 2')),
                      DropdownMenuItem(value: 'Other', child: Text('Other')),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _locationTier = v);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${Formatters.formatCurrency(estimate.minCost)} - ${Formatters.formatCurrency(estimate.maxCost)}',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 10),
                      if (estimate.breakdown.isEmpty)
                        const Text('No repair items logged from current checks yet.')
                      else
                        for (final line in estimate.breakdown.entries)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Row(
                              children: [
                                Expanded(child: Text(line.key)),
                                Text(
                                  line.value,
                                  style: const TextStyle(fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              DisclaimerBanner(message: estimate.disclaimer),
            ],
          ),
        );
      },
    );
  }
}
