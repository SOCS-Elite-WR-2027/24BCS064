import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/buying_recommendation.dart';
import '../../services/engines/buying_recommendation_engine.dart';
import '../../services/engines/health_score_engine.dart';
import '../../services/engines/repair_cost_estimator.dart';
import '../../state/app_state.dart';
import 'health_score_screen.dart';

class RecommendationScreen extends StatelessWidget {
  const RecommendationScreen({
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
        if (active == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Buying Recommendation')),
            body: const Center(child: Text('Start a vehicle inspection first.')),
          );
        }

        final score = const HealthScoreEngine().calculateForRecord(active);
        final estimate = const RepairCostEstimator().estimateForRecord(active);
        final rec = const BuyingRecommendationEngine().evaluate(
          score,
          estimate: estimate,
          askingPrice: active.vehicle?.askingPrice,
        );

        final (title, color, icon) = switch (rec.verdict) {
          RecommendationVerdict.recommended => (
              'Recommended',
              AppColors.good,
              Icons.check_circle_outline,
            ),
          RecommendationVerdict.buyOnlyAfterRepairs => (
              'Buy Only After Repairs',
              AppColors.attention,
              Icons.build_circle_outlined,
            ),
          RecommendationVerdict.avoidBuying => (
              'Avoid Buying',
              AppColors.damaged,
              Icons.dangerous_outlined,
            ),
        };

        return Scaffold(
          appBar: AppBar(title: const Text('Buying Recommendation')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                color: color.withValues(alpha: 0.12),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Icon(icon, size: 52, color: color),
                      const SizedBox(height: 10),
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: color,
                            ),
                      ),
                      const SizedBox(height: 6),
                      Text(active.vehicleLabel),
                      const SizedBox(height: 8),
                      Text(
                        'Health Score: ${score.overallScore}/100 • Repairs: ${Formatters.formatCurrency(estimate.minCost)} - ${Formatters.formatCurrency(estimate.maxCost)}',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Reasoning',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final reason in rec.reasons)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text('• $reason'),
                        ),
                    ],
                  ),
                ),
              ),
              if (rec.safetyBlockers.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  'Safety-Critical Blockers',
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
                        for (final b in rec.safetyBlockers)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Text('• $b'),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => HealthScoreScreen(appState: appState),
                  ),
                ),
                icon: const Icon(Icons.analytics_outlined),
                label: const Text('View Full Score & Repair Breakdown'),
              ),
            ],
          ),
        );
      },
    );
  }
}
