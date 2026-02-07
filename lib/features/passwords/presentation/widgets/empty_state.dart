import 'package:flutter/material.dart';
import '../../../../core/constants/strings_es.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/text_styles.dart';

/// Empty state widget with plant illustration.
class EmptyStateWidget extends StatelessWidget {
  const EmptyStateWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Plant illustration
            _buildPlantIllustration(),
            const SizedBox(height: 32),

            // Title
            Text(
              StringsEs.passwordListEmpty,
              style: AppTextStyles.headlineMedium.copyWith(
                color: AppColors.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),

            // Hint
            Text(
              StringsEs.passwordListEmptyHint,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textMuted,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlantIllustration() {
    return SizedBox(
      width: 150,
      height: 150,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Pot
          Positioned(
            bottom: 0,
            child: Container(
              width: 80,
              height: 50,
              decoration: BoxDecoration(
                color: AppColors.secondaryLight,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(4),
                  topRight: Radius.circular(4),
                  bottomLeft: Radius.circular(12),
                  bottomRight: Radius.circular(12),
                ),
                border: Border.all(
                  color: AppColors.secondary,
                  width: 2,
                ),
              ),
            ),
          ),

          // Soil
          Positioned(
            bottom: 35,
            child: Container(
              width: 60,
              height: 12,
              decoration: BoxDecoration(
                color: AppColors.secondaryDark.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),

          // Stem
          Positioned(
            bottom: 40,
            child: Container(
              width: 4,
              height: 50,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // Leaves
          Positioned(
            bottom: 60,
            left: 60,
            child: Transform.rotate(
              angle: -0.3,
              child: Icon(
                Icons.eco,
                color: AppColors.primaryLight,
                size: 32,
              ),
            ),
          ),
          Positioned(
            bottom: 75,
            right: 55,
            child: Transform.rotate(
              angle: 0.3,
              child: Icon(
                Icons.eco,
                color: AppColors.primary,
                size: 28,
              ),
            ),
          ),

          // Flower
          Positioned(
            top: 0,
            child: Icon(
              Icons.local_florist,
              color: AppColors.secondary,
              size: 48,
            ),
          ),
        ],
      ),
    );
  }
}
