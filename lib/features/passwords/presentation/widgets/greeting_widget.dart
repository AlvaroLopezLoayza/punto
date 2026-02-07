import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/data/user_settings_repository.dart';
import '../../../../core/utils/greeting_phrases.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/text_styles.dart';

/// Dialog to request user's name for personalized greetings
class UserNameDialog extends StatefulWidget {
  const UserNameDialog({super.key});

  @override
  State<UserNameDialog> createState() => _UserNameDialogState();
}

class _UserNameDialogState extends State<UserNameDialog> {
  final TextEditingController _nameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person_outline,
                  size: 32,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 16),

              // Title
              Text(
                '¡Bienvenido/a!',
                style: AppTextStyles.titleLarge,
              ),
              const SizedBox(height: 8),

              // Description
              Text(
                'Para personalizar tu experiencia, ¿cómo te gustaría que te llame?',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),

              // Name input
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Tu nombre',
                  hintText: 'Ej: María',
                  prefixIcon: Icon(Icons.edit_outlined),
                ),
                textCapitalization: TextCapitalization.words,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Por favor ingresa tu nombre';
                  }
                  return null;
                },
                onFieldSubmitted: (_) => _saveName(),
              ),
              const SizedBox(height: 24),

              // Save button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveName,
                  child: const Text('Guardar'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _saveName() async {
    if (!_formKey.currentState!.validate()) return;

    final name = _nameController.text.trim();
    final settingsRepo = Get.find<UserSettingsRepository>();
    await settingsRepo.saveUserName(name);

    if (mounted) {
      Navigator.of(context).pop(name);
    }
  }
}

/// Widget to display personalized greeting with mood regulation phrase
class GreetingWidget extends StatelessWidget {
  final String userName;

  const GreetingWidget({
    super.key,
    required this.userName,
  });

  @override
  Widget build(BuildContext context) {
    // Use the new time-based greeting method
    final greeting = GreetingPhrases.getByTime(userName);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: isDark
            ? AppColors.darkCardGradient
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.primaryLight.withValues(alpha: 0.3),
                  AppColors.secondaryLight.withValues(alpha: 0.3),
                ],
              ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? AppColors.darkCardBorderGlow
              : AppColors.primary.withValues(alpha: 0.2),
          width: isDark ? 1.5 : 1,
        ),
        boxShadow: isDark
            ? [
                BoxShadow(
                  color: AppColors.darkGlow,
                  blurRadius: 12,
                  spreadRadius: 1,
                  offset: const Offset(0, 0),
                ),
              ]
            : null,
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkPrimary.withValues(alpha: 0.2)
                  : AppColors.primary.withValues(alpha: 0.2),
              shape: BoxShape.circle,
              boxShadow: isDark
                  ? [
                      BoxShadow(
                        color: AppColors.darkGlow,
                        blurRadius: 8,
                        spreadRadius: 2,
                      )
                    ]
                  : null,
            ),
            child: Icon(
              Icons.favorite_outline,
              color: isDark ? AppColors.darkPrimary : AppColors.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              greeting,
              style: AppTextStyles.bodyMedium.copyWith(
                color: isDark ? AppColors.darkOnSurface : AppColors.onSurface,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
