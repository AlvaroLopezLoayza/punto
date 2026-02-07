import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../../core/constants/strings_es.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../auth/presentation/widgets/flower_decoration.dart';
import '../../../auth/presentation/widgets/sunflower_asterisk_icon.dart';
import '../controllers/password_controller.dart';
import '../widgets/password_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/greeting_widget.dart';
import '../../../../core/data/user_settings_repository.dart';
import '../../../settings/presentation/pages/user_settings_page.dart';
import 'add_edit_password_page.dart';

/// Main password list page.
class PasswordListPage extends StatefulWidget {
  const PasswordListPage({super.key});

  @override
  State<PasswordListPage> createState() => _PasswordListPageState();
}

class _PasswordListPageState extends State<PasswordListPage> {
  String? _userName;

  @override
  void initState() {
    super.initState();
    _checkUserName();
  }

  Future<void> _checkUserName() async {
    final settingsRepo = Get.find<UserSettingsRepository>();
    final hasName = await settingsRepo.hasUserName();

    if (!hasName && mounted) {
      // Show dialog to get user name
      final name = await showDialog<String>(
        context: context,
        barrierDismissible: false,
        builder: (context) => const UserNameDialog(),
      );
      if (name != null && mounted) {
        setState(() {
          _userName = name;
        });
      }
    } else {
      final name = await settingsRepo.getUserName();
      if (mounted) {
        setState(() {
          _userName = name;
        });
      }
    }
  }

  PasswordController get controller => Get.find<PasswordController>();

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
              // Background decoration (dimmer in dark mode)
              Positioned(
                top: -30,
                right: -30,
                child: FlowerDecoration(
                  size: 120,
                  opacity: isDark ? 0.06 : 0.15,
                ),
              ),

              // Main content
              Column(
                children: [
                  // App bar
                  _buildAppBar(context),

                  // Greeting widget
                  if (_userName != null) GreetingWidget(userName: _userName!),

                  // Search bar
                  _buildSearchBar(),

                  // Password list
                  Expanded(
                    child: Obx(() {
                      if (controller.isLoading && controller.passwords.isEmpty) {
                        return Center(
                          child: CircularProgressIndicator(
                            color: isDark ? AppColors.darkPrimary : AppColors.primary,
                          ),
                        );
                      }

                      if (controller.isEmpty) {
                        return const EmptyStateWidget();
                      }

                      return RefreshIndicator(
                        onRefresh: controller.loadPasswords,
                        color: isDark ? AppColors.darkPrimary : AppColors.primary,
                        child: ListView.builder(
                          cacheExtent: 500, // Pre-render items for smoother scroll
                          padding: const EdgeInsets.only(
                            top: 8,
                            bottom: 100,
                          ),
                          itemCount: controller.passwords.length,
                          itemBuilder: (context, index) {
                            final password = controller.passwords[index];
                            return PasswordCard(
                              key: ValueKey(password.id),
                              entry: password,
                              onTap: () => _navigateToEdit(context, password),
                              onDelete: () => _confirmDelete(context, password.id),
                            );
                          },
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: _buildFab(context),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          // Flower icon
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurfaceVariant : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: isDark
                  ? Border.all(
                      color: AppColors.darkPrimary.withValues(alpha: 0.4),
                      width: 1,
                    )
                  : null,
              boxShadow: [
                BoxShadow(
                  color: isDark
                      ? AppColors.darkGlow
                      : AppColors.sunflowerPetal.withValues(alpha: 0.3),
                  blurRadius: isDark ? 12 : 8,
                  spreadRadius: isDark ? 1 : 0,
                  offset: Offset(0, isDark ? 0 : 2),
                ),
              ],
            ),
            child: Center(
              child: SunflowerAsteriskIcon(
                size: 32,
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
          ),
          const SizedBox(width: 12),

          // Title
          Text(
            StringsEs.passwordListTitle,
            style: AppTextStyles.headlineMedium.copyWith(
              color: isDark ? AppColors.darkOnSurface : AppColors.onSurface,
            ),
          ),

          const Spacer(),

          // Password count
          Obx(() => Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkPrimary.withValues(alpha: 0.2)
                      : AppColors.secondaryLight,
                  borderRadius: BorderRadius.circular(20),
                  border: isDark
                      ? Border.all(
                          color: AppColors.darkPrimary.withValues(alpha: 0.5),
                          width: 1,
                        )
                      : null,
                ),
                child: Text(
                  '${controller.passwords.length}',
                  style: AppTextStyles.labelLarge.copyWith(
                    color: isDark
                        ? AppColors.darkPrimary
                        : AppColors.secondaryDark,
                  ),
                ),
              )),
          const SizedBox(width: 8),

          // Settings button
          IconButton(
            icon: const Icon(Icons.settings_rounded),
            onPressed: _navigateToSettings,
            color: isDark ? AppColors.darkOnSurface : AppColors.onSurface,
            tooltip: StringsEs.settingsTitle,
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: TextField(
        onChanged: controller.search,
        decoration: InputDecoration(
          hintText: StringsEs.passwordSearchHint,
          prefixIcon: Icon(
            Icons.search,
            color: isDark ? AppColors.darkOnSurfaceVariant : AppColors.textMuted,
          ),
          suffixIcon: Obx(() {
            if (controller.searchQuery.isEmpty) {
              return const SizedBox.shrink();
            }
            return IconButton(
              icon: Icon(
                Icons.clear,
                color: isDark
                    ? AppColors.darkOnSurfaceVariant
                    : AppColors.textMuted,
              ),
              onPressed: () {
                controller.search('');
                FocusScope.of(Get.context!).unfocus();
              },
            );
          }),
        ),
      ),
    );
  }

  Widget _buildFab(BuildContext context) {
    return FloatingActionButton(
      onPressed: () => _navigateToAdd(context),
      child: const Icon(Icons.add, size: 28),
    );
  }

  void _navigateToAdd(BuildContext context) {
    HapticFeedback.lightImpact();
    controller.clearSelection();
    Get.to(
      () => const AddEditPasswordPage(),
      transition: Transition.downToUp,
      duration: const Duration(milliseconds: 300),
    );
  }

  void _navigateToEdit(BuildContext context, password) {
    HapticFeedback.lightImpact();
    controller.selectPassword(password);
    Get.to(
      () => const AddEditPasswordPage(),
      transition: Transition.rightToLeft,
      duration: const Duration(milliseconds: 250),
    );
  }

  void _confirmDelete(BuildContext context, String id) {
    HapticFeedback.mediumImpact();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          StringsEs.deleteConfirmTitle,
          style: AppTextStyles.titleLarge,
        ),
        content: Text(
          StringsEs.deleteConfirmMessage,
          style: AppTextStyles.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(StringsEs.deleteConfirmNo),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              controller.deletePasswordById(id).then((success) {
                if (success) {
                  Get.snackbar(
                    StringsEs.successDeleted,
                    '',
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: AppColors.primaryLight,
                    colorText: AppColors.onSurface,
                  );
                }
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: Text(StringsEs.deleteConfirmYes),
          ),
        ],
      ),
    );
  }

  void _navigateToSettings() async {
    HapticFeedback.lightImpact();
    final result = await Get.to(
      () => const UserSettingsPage(),
      transition: Transition.rightToLeft,
      duration: const Duration(milliseconds: 250),
    );

    // Refresh user name if it was updated
    if (result != null && mounted) {
      setState(() {
        _userName = result as String;
      });
    }
  }
}
