import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../theme/app_colors.dart';

class BrandLogo extends StatelessWidget {
  const BrandLogo({
    super.key,
    this.size = 40,
    this.showText = true,
    this.showSubtitle = false,
    this.onDark = false,
  });

  final double size;
  final bool showText;
  final bool showSubtitle;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final textColor = onDark ? Colors.white : Theme.of(context).colorScheme.onSurface;
    final subtitleColor = onDark ? Colors.white70 : AppColors.uninspected;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.navy, AppColors.navyLight],
            ),
            borderRadius: BorderRadius.circular(size * 0.28),
            border: Border.all(color: AppColors.orange, width: 2),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.directions_car_filled,
                color: Colors.white,
                size: size * 0.56,
              ),
              Positioned(
                right: size * 0.12,
                bottom: size * 0.12,
                child: Icon(
                  Icons.verified,
                  color: AppColors.orange,
                  size: size * 0.28,
                ),
              ),
            ],
          ),
        ),
        if (showText) ...[
          const SizedBox(width: 10),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppConstants.brandName,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: textColor,
                    ),
              ),
              if (showSubtitle)
                Text(
                  'Used Vehicle Inspector',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: subtitleColor,
                      ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
