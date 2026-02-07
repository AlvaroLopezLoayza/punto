import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import '../../../../core/constants/strings_es.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/text_styles.dart';
import '../../domain/entities/password_entry.dart';

/// Password card widget for the list.
class PasswordCard extends StatefulWidget {
  final PasswordEntry entry;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const PasswordCard({
    super.key,
    required this.entry,
    required this.onTap,
    required this.onDelete,
  });

  @override
  State<PasswordCard> createState() => _PasswordCardState();
}

class _PasswordCardState extends State<PasswordCard> {
  bool _isPasswordVisible = false;
  Timer? _hideTimer;

  @override
  void dispose() {
    _hideTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Material(
        color: isDark ? AppColors.darkSurfaceVariant : Colors.white,
        borderRadius: BorderRadius.circular(16),
        elevation: 0,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark
                  ? AppColors.darkCardBorderBright
                  : AppColors.cardBorder,
              width: isDark ? 1.5 : 1,
            ),
            gradient: isDark ? AppColors.darkCardGradient : null,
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
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header row
                  Row(
                    children: [
                      // Icon
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.darkPrimary.withValues(alpha: 0.2)
                              : AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(10),
                          border: isDark
                              ? Border.all(
                                  color: AppColors.darkPrimary.withValues(alpha: 0.4),
                                  width: 1,
                                )
                              : null,
                        ),
                        child: Center(
                          child: Text(
                            widget.entry.title.isNotEmpty
                                ? widget.entry.title[0].toUpperCase()
                                : '?',
                            style: AppTextStyles.titleLarge.copyWith(
                              color: isDark
                                  ? AppColors.darkPrimary
                                  : AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Title and description
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.entry.title,
                              style: AppTextStyles.titleMedium,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (widget.entry.description != null &&
                                widget.entry.description!.isNotEmpty)
                              Text(
                                widget.entry.description!,
                                style: AppTextStyles.bodySmall,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        ),
                      ),

                      // Delete button
                      IconButton(
                        icon: Icon(
                          Icons.delete_outline,
                          color: isDark
                              ? AppColors.darkOnSurfaceVariant
                              : AppColors.textMuted,
                          size: 20,
                        ),
                        onPressed: widget.onDelete,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Password row
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkSurface
                          : AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(10),
                      border: isDark
                          ? Border.all(
                              color: AppColors.darkCardBorder,
                              width: 1,
                            )
                          : null,
                    ),
                    child: Row(
                      children: [
                        // Password display
                        Expanded(
                          child: Text(
                            _isPasswordVisible
                                ? widget.entry.password
                                : '•' * widget.entry.password.length.clamp(8, 16),
                            style: AppTextStyles.password,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),

                        // Toggle visibility
                        IconButton(
                          icon: Icon(
                            _isPasswordVisible
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: isDark
                                ? AppColors.darkOnSurfaceVariant
                                : AppColors.textMuted,
                            size: 20,
                          ),
                          onPressed: _togglePasswordVisibility,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 32,
                            minHeight: 32,
                          ),
                        ),

                        // Copy button
                        IconButton(
                          icon: Icon(
                            Icons.copy_outlined,
                            color: isDark ? AppColors.darkPrimary : AppColors.primary,
                            size: 20,
                          ),
                          onPressed: () => _copyPassword(context),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 32,
                            minHeight: 32,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _togglePasswordVisibility() {
    HapticFeedback.selectionClick();
    setState(() {
      _isPasswordVisible = !_isPasswordVisible;
    });

    // Auto-hide after 10 seconds
    if (_isPasswordVisible) {
      _hideTimer?.cancel();
      _hideTimer = Timer(const Duration(seconds: 10), () {
        if (mounted) {
          setState(() => _isPasswordVisible = false);
        }
      });
    }
  }

  void _copyPassword(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    HapticFeedback.mediumImpact();
    Clipboard.setData(ClipboardData(text: widget.entry.password));

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              StringsEs.passwordCopied,
              style: AppTextStyles.titleSmall.copyWith(
                color: isDark ? AppColors.darkBackground : Colors.white,
              ),
            ),
            Text(
              StringsEs.passwordCopiedHint,
              style: AppTextStyles.bodySmall.copyWith(
                color: isDark
                    ? AppColors.darkBackground.withValues(alpha: 0.8)
                    : Colors.white.withValues(alpha: 0.8),
              ),
            ),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? AppColors.darkPrimary : AppColors.onSurface,
        duration: const Duration(seconds: 3),
      ),
    );

    // Clear clipboard after 60 seconds
    Future.delayed(const Duration(seconds: 60), () {
      Clipboard.setData(const ClipboardData(text: ''));
    });
  }
}
