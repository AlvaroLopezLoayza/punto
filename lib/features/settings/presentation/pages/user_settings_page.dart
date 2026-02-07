import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../../core/constants/strings_es.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../auth/presentation/widgets/flower_decoration.dart';
import '../controllers/user_settings_controller.dart';
import '../widgets/backup_password_dialog.dart';

/// User settings page for managing profile and preferences.
class UserSettingsPage extends StatefulWidget {
  const UserSettingsPage({super.key});

  @override
  State<UserSettingsPage> createState() => _UserSettingsPageState();
}

class _UserSettingsPageState extends State<UserSettingsPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _nameFocusNode = FocusNode();

  UserSettingsController get controller => Get.find<UserSettingsController>();

  @override
  void initState() {
    super.initState();
    // Initialize with current user name
    if (controller.userName != null) {
      _nameController.text = controller.userName!;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nameFocusNode.dispose();
    super.dispose();
  }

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
              // Background decoration
              Positioned(
                top: -50,
                right: -50,
                child: FlowerDecoration(
                  size: 150,
                  opacity: isDark ? 0.08 : 0.12,
                ),
              ),

              // Main content
              Column(
                children: [
                  _buildAppBar(context, isDark),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 8),
                            _buildProfileHeader(isDark),
                            const SizedBox(height: 32),
                            _buildUserSection(isDark),
                            const SizedBox(height: 32),
                            _buildBackupSection(isDark),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          // Back button
          IconButton(
            icon: Icon(
              Icons.arrow_back_rounded,
              color: isDark ? AppColors.darkOnSurface : AppColors.onSurface,
            ),
            onPressed: () {
              HapticFeedback.lightImpact();
              Get.back(result: controller.userName);
            },
          ),
          const SizedBox(width: 8),

          // Title
          Text(
            StringsEs.settingsTitle,
            style: AppTextStyles.headlineMedium.copyWith(
              color: isDark ? AppColors.darkOnSurface : AppColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileHeader(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(24),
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
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? AppColors.darkCardBorderGlow
              : AppColors.primary.withValues(alpha: 0.2),
          width: isDark ? 2 : 1,
        ),
        boxShadow: isDark
            ? [
                BoxShadow(
                  color: AppColors.darkShadowGlow,
                  blurRadius: 20,
                  spreadRadius: 2,
                  offset: const Offset(0, 0),
                ),
              ]
            : null,
      ),
      child: Column(
        children: [
          // Profile icon
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkPrimary.withValues(alpha: 0.2)
                  : AppColors.primaryLight,
              shape: BoxShape.circle,
              border: Border.all(
                color: isDark ? AppColors.darkPrimary : AppColors.primary,
                width: 2,
              ),
              boxShadow: isDark
                  ? [
                      BoxShadow(
                        color: AppColors.darkGlow,
                        blurRadius: 15,
                        spreadRadius: 3,
                        offset: const Offset(0, 0),
                      ),
                    ]
                  : null,
            ),
            child: Icon(
              Icons.person_rounded,
              size: 40,
              color: isDark ? AppColors.darkPrimary : AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),

          // User name display
          Obx(() {
            if (controller.isLoading) {
              return const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              );
            }
            return Text(
              controller.userName ?? 'Usuario',
              style: AppTextStyles.titleLarge.copyWith(
                color: isDark ? AppColors.darkOnSurface : AppColors.onSurface,
                fontWeight: FontWeight.bold,
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildUserSection(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section title
        Text(
          StringsEs.settingsUserSection,
          style: AppTextStyles.titleMedium.copyWith(
            color: isDark
                ? AppColors.darkOnSurfaceVariant
                : AppColors.onSurfaceVariant,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),

        // Name input card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurfaceVariant : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark
                  ? AppColors.darkCardBorderBright
                  : AppColors.cardBorder,
              width: isDark ? 1.5 : 1,
            ),
            boxShadow: isDark
                ? [
                    BoxShadow(
                      color: AppColors.darkGlow,
                      blurRadius: 10,
                      spreadRadius: 1,
                      offset: const Offset(0, 0),
                    ),
                  ]
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Name field
              TextFormField(
                controller: _nameController,
                focusNode: _nameFocusNode,
                decoration: InputDecoration(
                  labelText: StringsEs.settingsNameLabel,
                  hintText: StringsEs.settingsNameHint,
                  prefixIcon: Icon(
                    Icons.edit_outlined,
                    color: isDark ? AppColors.darkPrimary : AppColors.primary,
                  ),
                ),
                textCapitalization: TextCapitalization.words,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return StringsEs.settingsNameEmpty;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Save button
              Obx(() {
                final isSaving = controller.isSaving;
                return Container(
                  decoration: isDark
                      ? BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.darkGlowStrong,
                              blurRadius: 15,
                              spreadRadius: 2,
                              offset: const Offset(0, 0),
                            ),
                          ],
                        )
                      : null,
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isSaving ? null : _saveName,
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            isDark ? AppColors.darkPrimary : AppColors.primary,
                        foregroundColor: isDark
                            ? AppColors.darkBackground
                            : AppColors.onPrimary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: isSaving
                          ? SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: isDark
                                    ? AppColors.darkBackground
                                    : AppColors.onPrimary,
                              ),
                            )
                          : Text(
                              StringsEs.settingsSave,
                              style: AppTextStyles.button,
                            ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }


  Widget _buildBackupSection(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section title
        Text(
          StringsEs.backupTitle,
          style: AppTextStyles.titleMedium.copyWith(
            color: isDark
                ? AppColors.darkOnSurfaceVariant
                : AppColors.onSurfaceVariant,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),

        // Action Buttons
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurfaceVariant : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark
                  ? AppColors.darkCardBorderBright
                  : AppColors.cardBorder,
              width: isDark ? 1.5 : 1,
            ),
            boxShadow: isDark
                ? [
                    BoxShadow(
                      color: AppColors.darkGlow,
                      blurRadius: 10,
                      spreadRadius: 1,
                      offset: const Offset(0, 0),
                    ),
                  ]
                : null,
          ),
          child: Column(
            children: [
              _buildBackupButton(
                context,
                isDark: isDark,
                icon: Icons.upload_file_rounded,
                label: StringsEs.backupExport,
                onPressed: () async {
                  // Show password dialog
                  final password = await showDialog<String>(
                    context: context,
                    builder: (context) => const BackupPasswordDialog(isExport: true),
                  );

                  if (password != null && password.isNotEmpty) {
                    await controller.exportBackup(password);
                  }
                },
              ),
              const SizedBox(height: 16),
              Divider(
                color: isDark ? AppColors.darkCardBorder : AppColors.cardBorder,
                height: 1,
              ),
              const SizedBox(height: 16),
              _buildBackupButton(
                context,
                isDark: isDark,
                icon: Icons.download_rounded,
                label: StringsEs.backupImport,
                onPressed: () async {
                  // Show confirmation/password dialog
                  // For import we need password to decrypt.
                  final password = await showDialog<String>(
                    context: context,
                    builder: (context) => const BackupPasswordDialog(isExport: false),
                  );

                  if (password != null && password.isNotEmpty) {
                    await controller.importBackup(password);
                  }
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBackupButton(
    BuildContext context, {
    required bool isDark,
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkPrimary.withValues(alpha: 0.1)
                    : AppColors.primaryLight.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: isDark ? AppColors.darkPrimary : AppColors.primary,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: isDark ? AppColors.darkOnSurface : AppColors.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: isDark ? AppColors.darkOnSurfaceVariant : AppColors.onSurfaceVariant,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveName() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    HapticFeedback.mediumImpact();
    _nameFocusNode.unfocus();

    final newName = _nameController.text.trim();
    final success = await controller.updateUserName(newName);

    if (success && mounted) {
      Get.snackbar(
        StringsEs.settingsNameUpdated,
        '',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? AppColors.darkPrimary
            : AppColors.primaryLight,
        colorText: Theme.of(context).brightness == Brightness.dark
            ? AppColors.darkBackground
            : AppColors.onSurface,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
        duration: const Duration(seconds: 2),
      );
    } else if (!success && mounted) {
      Get.snackbar(
        StringsEs.errorGeneric,
        '',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.error,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
    }
  }
}
