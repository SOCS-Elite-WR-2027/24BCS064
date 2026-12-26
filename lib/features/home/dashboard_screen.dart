import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/brand_logo.dart';
import '../../core/widgets/progress_card.dart';
import '../../models/inspection_record.dart';
import '../../state/app_state.dart';
import '../inspections/vehicle_form_screen.dart';
import '../inspections/vehicle_history_screen.dart';
import '../profile/help_support_screen.dart';
import '../profile/notifications_screen.dart';
import '../reports/reports_list_screen.dart';
import '../smart/ai_damage_screen.dart';
import '../smart/recommendation_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.appState,
    this.onNavigateToTab,
  });

  final AppState appState;
  final ValueChanged<int>? onNavigateToTab;

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = appState.currentUser;
    final inspections = appState.inspections;
    final completed = inspections
        .where((i) => i.status == InspectionStatus.complete)
        .length;
    final avgProgress = inspections.isEmpty
        ? 0.0
        : inspections.map((i) => i.completionRatio).reduce((a, b) => a + b) /
            inspections.length;
    final unread = appState.unreadNotificationCount;

    final actions = <_DashboardAction>[
      _DashboardAction(
        icon: Icons.add_circle_outline,
        title: 'Start New Vehicle Inspection',
        subtitle: 'Enter vehicle info and begin guided checks',
        color: AppColors.orange,
        onTap: () => _open(context, VehicleFormScreen(appState: appState)),
      ),
      _DashboardAction(
        icon: Icons.folder_outlined,
        title: 'My Inspections',
        subtitle: '${inspections.length} saved inspections',
        color: AppColors.navyLight,
        onTap: () => onNavigateToTab?.call(1),
      ),
      _DashboardAction(
        icon: Icons.history,
        title: 'Vehicle History Check',
        subtitle: 'Review service logs and ownership records',
        color: const Color(0xFF0284C7),
        onTap: () => _open(context, VehicleHistoryScreen(appState: appState)),
      ),
      _DashboardAction(
        icon: Icons.car_crash_outlined,
        title: 'Damage Detection',
        subtitle: 'Upload photos and inspect visible damage',
        color: AppColors.damaged,
        onTap: () => _open(context, AiDamageScreen(appState: appState)),
      ),
      _DashboardAction(
        icon: Icons.picture_as_pdf_outlined,
        title: 'Inspection Reports',
        subtitle: 'View, share, or delete generated PDFs',
        color: const Color(0xFF7C3AED),
        onTap: () => _open(context, ReportsListScreen(appState: appState)),
      ),
      _DashboardAction(
        icon: Icons.verified_outlined,
        title: 'Buying Recommendations',
        subtitle: 'Recommended, Repair First, or Avoid verdicts',
        color: AppColors.good,
        onTap: () => _open(context, RecommendationScreen(appState: appState)),
      ),
      _DashboardAction(
        icon: Icons.help_outline,
        title: 'Help and Support',
        subtitle: 'Inspection tips, FAQs, and disclaimers',
        color: AppColors.attention,
        onTap: () => _open(context, const HelpSupportScreen()),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const BrandLogo(size: 32, showText: true, onDark: true),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            onPressed: () => _open(context, NotificationsScreen(appState: appState)),
            icon: Badge(
              isLabelVisible: unread > 0,
              label: Text('$unread'),
              child: const Icon(Icons.notifications_outlined),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.navy, AppColors.navyLight],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user == null ? 'Welcome to BuyRight Auto' : 'Hello, ${user.name}',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Check hidden damage, mechanical health, and paperwork before buying.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white70,
                      ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => _open(context, VehicleFormScreen(appState: appState)),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('Start New Vehicle Inspection'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          ProgressCard(
            title: 'Inspection Progress Overview',
            subtitle:
                '$completed of ${inspections.length} inspections completed',
            progress: avgProgress,
            icon: Icons.analytics_outlined,
            onTap: () => onNavigateToTab?.call(2),
          ),
          const SizedBox(height: 18),
          Text(
            'Quick Actions',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 10),
          for (final action in actions) ...[
            Card(
              child: ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: action.color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(action.icon, color: action.color),
                ),
                title: Text(
                  action.title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(action.subtitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: action.onTap,
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _DashboardAction {
  const _DashboardAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;
}
