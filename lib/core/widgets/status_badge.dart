import 'package:flutter/material.dart';

import '../../models/checklist_item.dart';
import '../theme/app_colors.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.rating,
  });

  final ItemRating rating;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (rating) {
      ItemRating.good => ('Good', AppColors.good),
      ItemRating.needsAttention => ('Needs Attention', AppColors.attention),
      ItemRating.damaged => ('Damaged', AppColors.damaged),
      ItemRating.uninspected => ('Uninspected', AppColors.uninspected),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
