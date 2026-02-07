import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../../core/constants/strings_es.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/text_styles.dart';
import '../controllers/auth_controller.dart';

/// PIN input dialog with numeric keypad.
class PinInputDialog extends GetView<AuthController> {
  const PinInputDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final pinController = TextEditingController();

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.cardBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 24),

              // Title
              Obx(() => Text(
                    controller.pinDialogTitle,
                    style: AppTextStyles.headlineMedium,
                  )),
              const SizedBox(height: 8),
              Text(
                StringsEs.authPinHint,
                style: AppTextStyles.bodySmall,
              ),
              const SizedBox(height: 32),

              // PIN display
              Obx(() => _PinDisplay(
                    length: pinController.text.length,
                    maxLength: 4,
                  )),
              const SizedBox(height: 8),

              // Error message
              Obx(() {
                final error = controller.errorMessage;
                if (error == null) return const SizedBox(height: 20);

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    error,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                );
              }),
              const SizedBox(height: 16),

              // Numeric keypad
              _NumericKeypad(
                onKeyPressed: (key) {
                  HapticFeedback.lightImpact();
                  if (key == 'delete') {
                    if (pinController.text.isNotEmpty) {
                      pinController.text = pinController.text
                          .substring(0, pinController.text.length - 1);
                    }
                  } else if (key == 'clear') {
                    pinController.text = '';
                  } else {
                    if (pinController.text.length < 4) {
                      pinController.text += key;

                      // Auto-submit when 4 digits entered
                      if (pinController.text.length == 4) {
                        _submitPin(context, pinController.text);
                        pinController.text = '';
                      }
                    }
                  }
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  void _submitPin(BuildContext context, String pin) {
    controller.clearError();
    // Capture navigator before async gap
    final navigator = Navigator.of(context);
    controller.verifyPin(pin).then((_) {
      if (controller.isAuthenticated) {
        navigator.pop();
      }
    });
  }
}

/// PIN display dots.
class _PinDisplay extends StatelessWidget {
  final int length;
  final int maxLength;

  const _PinDisplay({
    required this.length,
    required this.maxLength,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(maxLength, (index) {
        final isFilled = index < length;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          margin: const EdgeInsets.symmetric(horizontal: 8),
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: isFilled ? AppColors.primary : Colors.transparent,
            border: Border.all(
              color: isFilled ? AppColors.primary : AppColors.cardBorder,
              width: 2,
            ),
            shape: BoxShape.circle,
          ),
        );
      }),
    );
  }
}

/// Numeric keypad widget.
class _NumericKeypad extends StatelessWidget {
  final Function(String) onKeyPressed;

  const _NumericKeypad({required this.onKeyPressed});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildRow(['1', '2', '3']),
        const SizedBox(height: 16),
        _buildRow(['4', '5', '6']),
        const SizedBox(height: 16),
        _buildRow(['7', '8', '9']),
        const SizedBox(height: 16),
        _buildRow(['', '0', 'delete']),
      ],
    );
  }

  Widget _buildRow(List<String> keys) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: keys.map((key) {
        if (key.isEmpty) {
          return const SizedBox(width: 72, height: 72);
        }
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: _KeypadButton(
            value: key,
            onPressed: () => onKeyPressed(key),
          ),
        );
      }).toList(),
    );
  }
}

/// Single keypad button.
class _KeypadButton extends StatelessWidget {
  final String value;
  final VoidCallback onPressed;

  const _KeypadButton({
    required this.value,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final isDelete = value == 'delete';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(36),
        child: Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: isDelete ? Colors.transparent : AppColors.primaryLight,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: isDelete
                ? const Icon(
                    Icons.backspace_outlined,
                    color: AppColors.onSurface,
                    size: 24,
                  )
                : Text(
                    value,
                    style: AppTextStyles.displaySmall.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
