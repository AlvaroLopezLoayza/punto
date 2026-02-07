import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../../core/constants/strings_es.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/text_styles.dart';
import '../../domain/entities/auth_entity.dart';
import '../controllers/auth_controller.dart';
import '../widgets/flower_decoration.dart';
import '../widgets/pin_input_dialog.dart';
import '../widgets/sunflower_asterisk_icon.dart';

/// Login page with biometric/PIN authentication.
class LoginPage extends GetView<AuthController> {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: isDark
              ? AppColors.darkBackgroundGradient
              : AppColors.backgroundGradient,
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Background flower decorations (dimmer in dark mode)
              Positioned(
                top: -50,
                right: -50,
                child: FlowerDecoration(
                  size: 200,
                  opacity: isDark ? 0.05 : 0.3,
                ),
              ),
              Positioned(
                bottom: -30,
                left: -30,
                child: FlowerDecoration(
                  size: 150,
                  opacity: isDark ? 0.04 : 0.2,
                ),
              ),
              Positioned(
                top: 100,
                left: -20,
                child: FlowerDecoration(
                  size: 80,
                  opacity: isDark ? 0.03 : 0.15,
                ),
              ),

              // Main content
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // App icon with flower
                      _buildAppIcon(),
                      const SizedBox(height: 32),

                      // Title
                      Text(
                        StringsEs.appName,
                        style: AppTextStyles.displayLarge.copyWith(
                          color: isDark
                              ? AppColors.darkOnSurface
                              : AppColors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        StringsEs.appTagline,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: isDark
                              ? AppColors.darkOnSurfaceVariant
                              : AppColors.textMuted,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 64),

                      // Auth button
                      _buildAuthButton(context),
                      const SizedBox(height: 24),

                      // Error message
                      Obx(() {
                        final error = controller.errorMessage;
                        if (error == null) return const SizedBox.shrink();

                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.darkSurfaceVariant
                                : AppColors.errorLight,
                            border: isDark
                                ? Border.all(
                                    color: AppColors.error.withValues(alpha: 0.3),
                                    width: 1,
                                  )
                                : null,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.error_outline,
                                color: AppColors.error,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  error,
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: AppColors.error,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppIcon() {
    return Builder(
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        
        return Container(
          width: 140,
          height: 140,
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurfaceVariant : Colors.white,
            shape: BoxShape.circle,
            border: isDark
                ? Border.all(
                    color: AppColors.darkCardBorderGlow.withValues(alpha: 0.3),
                    width: 2,
                  )
                : null,
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? AppColors.darkGlow
                    : AppColors.sunflowerPetal.withValues(alpha: 0.4),
                blurRadius: isDark ? 30 : 24,
                spreadRadius: isDark ? 5 : 0,
                offset: Offset(0, isDark ? 0 : 10),
              ),
            ],
          ),
          child: Center(
            child: SunflowerAsteriskIcon(
              size: 110,
              petalColor: isDark
                  ? AppColors.darkPrimary
                  : AppColors.sunflowerPetal,
              centerColor: isDark
                  ? AppColors.darkPrimaryLight
                  : AppColors.sunflowerCenter,
              asteriskColor: isDark
                  ? AppColors.darkBackground
                  : AppColors.sunflowerAsterisk,
            ),
          ),
        );
      },
    );
  }

  Widget _buildAuthButton(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Obx(() {
      final isLoading = controller.isLoading;
      final settings = controller.authSettings;

      if (isLoading) {
        return CircularProgressIndicator(
          color: isDark ? AppColors.darkPrimary : AppColors.primary,
        );
      }

      final hasBiometric = settings?.availableMethod != AuthMethod.none;

      return Column(
        children: [
          // Main auth button (biometric or PIN)
          GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              if (hasBiometric) {
                controller.authenticateWithBiometric();
              } else {
                _showPinDialog(context);
              }
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurfaceVariant : Colors.white,
                shape: BoxShape.circle,
                border: isDark
                    ? Border.all(
                        color: AppColors.darkPrimary.withValues(alpha: 0.5),
                        width: 2,
                      )
                    : null,
                boxShadow: [
                  BoxShadow(
                    color: isDark
                        ? AppColors.darkGlow
                        : AppColors.primary.withValues(alpha: 0.2),
                    blurRadius: isDark ? 20 : 15,
                    spreadRadius: isDark ? 3 : 0,
                    offset: Offset(0, isDark ? 0 : 5),
                  ),
                ],
              ),
              child: Icon(
                hasBiometric ? Icons.fingerprint : Icons.pin,
                color: isDark ? AppColors.darkPrimary : AppColors.primary,
                size: 40,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            StringsEs.authSubtitle,
            style: AppTextStyles.bodyMedium.copyWith(
              color: isDark
                  ? AppColors.darkOnSurfaceVariant
                  : AppColors.textMuted,
            ),
          ),

          // Alternative PIN button (if biometric available)
          if (hasBiometric && (settings?.pinEnabled ?? false)) ...[
            const SizedBox(height: 24),
            TextButton(
              onPressed: () => _showPinDialog(context),
              child: Text(
                StringsEs.authUsePin,
                style: AppTextStyles.button.copyWith(
                  color: isDark ? AppColors.darkPrimary : AppColors.primary,
                ),
              ),
            ),
          ],
        ],
      );
    });
  }

  void _showPinDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const PinInputDialog(),
    );
  }
}
