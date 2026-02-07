import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../../core/constants/strings_es.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/text_styles.dart';
import '../controllers/password_controller.dart';

/// Page for adding or editing a password entry.
class AddEditPasswordPage extends GetView<PasswordController> {
  const AddEditPasswordPage({super.key});

  bool get isEditing => controller.selectedPassword != null;

  @override
  Widget build(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final titleController = TextEditingController(
      text: controller.selectedPassword?.title ?? '',
    );
    final descriptionController = TextEditingController(
      text: controller.selectedPassword?.description ?? '',
    );
    final passwordController = TextEditingController(
      text: controller.selectedPassword?.password ?? '',
    );

    final isPasswordVisible = false.obs;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? StringsEs.editPasswordTitle : StringsEs.addPasswordTitle,
        ),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Get.back(),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              if (formKey.currentState?.validate() ?? false) {
                HapticFeedback.mediumImpact();

                bool success;
                if (isEditing) {
                  final updated = controller.selectedPassword!.copyWith(
                    title: titleController.text.trim(),
                    description: descriptionController.text.trim().isEmpty
                        ? null
                        : descriptionController.text.trim(),
                    password: passwordController.text,
                    updatedAt: DateTime.now(),
                  );
                  success = await controller.updateExistingPassword(updated);
                } else {
                  success = await controller.addNewPassword(
                    title: titleController.text.trim(),
                    description: descriptionController.text.trim().isEmpty
                        ? null
                        : descriptionController.text.trim(),
                    password: passwordController.text,
                  );
                }

                if (success) {
                  Get.back();
                  Get.snackbar(
                    StringsEs.successSaved,
                    '',
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: AppColors.primaryLight,
                    colorText: AppColors.onSurface,
                  );
                }
              }
            },
            child: Text(
              StringsEs.passwordSave,
              style: AppTextStyles.button.copyWith(
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: Theme.of(context).brightness == Brightness.dark
              ? AppColors.darkBackgroundGradient
              : AppColors.backgroundGradient,
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Title field
                  Text(
                    StringsEs.passwordFieldTitle,
                    style: AppTextStyles.labelLarge,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: titleController,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      hintText: StringsEs.passwordFieldTitleHint,
                      prefixIcon: const Icon(Icons.label_outline),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return StringsEs.validationTitleRequired;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),

                  // Description field
                  Text(
                    StringsEs.passwordFieldDescription,
                    style: AppTextStyles.labelLarge,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: descriptionController,
                    textCapitalization: TextCapitalization.sentences,
                    maxLines: 2,
                    decoration: InputDecoration(
                      hintText: StringsEs.passwordFieldDescriptionHint,
                      prefixIcon: const Icon(Icons.notes_outlined),
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Password field
                  Text(
                    StringsEs.passwordFieldPassword,
                    style: AppTextStyles.labelLarge,
                  ),
                  const SizedBox(height: 8),
                  Obx(() => TextFormField(
                        controller: passwordController,
                        obscureText: !isPasswordVisible.value,
                        decoration: InputDecoration(
                          hintText: StringsEs.passwordFieldPasswordHint,
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: Icon(
                                  isPasswordVisible.value
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                ),
                                onPressed: () {
                                  isPasswordVisible.value =
                                      !isPasswordVisible.value;
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.auto_awesome),
                                onPressed: () {
                                  passwordController.text =
                                      _generatePassword();
                                  HapticFeedback.lightImpact();
                                },
                                tooltip: StringsEs.passwordGenerate,
                              ),
                            ],
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return StringsEs.validationPasswordRequired;
                          }
                          if (value.length < 4) {
                            return StringsEs.validationPasswordTooShort;
                          }
                          return null;
                        },
                      )),
                  const SizedBox(height: 32),

                  // Error message
                  Obx(() {
                    final error = controller.errorMessage;
                    if (error == null) return const SizedBox.shrink();

                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.errorLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: AppColors.error,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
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
        ),
      ),
    );
  }

  /// Generate a random secure password.
  String _generatePassword({int length = 8}) {
    const chars =
        'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789!@#\$%&*';
    final random = Random.secure();
    return List.generate(length, (_) => chars[random.nextInt(chars.length)])
        .join();
  }
}
