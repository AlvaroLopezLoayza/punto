import 'package:flutter/material.dart';
import '../../../../core/constants/strings_es.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/text_styles.dart';

/// Dialog for entering encryption/decryption password for backups
class BackupPasswordDialog extends StatefulWidget {
  final bool isExport;

  const BackupPasswordDialog({
    super.key,
    required this.isExport,
  });

  @override
  State<BackupPasswordDialog> createState() => _BackupPasswordDialogState();
}

class _BackupPasswordDialogState extends State<BackupPasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscureText = true;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      Navigator.of(context).pop(_passwordController.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark ? AppColors.darkPrimary : AppColors.primary;

    return AlertDialog(
      backgroundColor: isDark ? AppColors.darkSurfaceVariant : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Column(
        children: [
          Icon(
            widget.isExport ? Icons.lock_outline : Icons.lock_open_rounded,
            color: primaryColor,
            size: 48,
          ),
          const SizedBox(height: 16),
          Text(
            widget.isExport
                ? StringsEs.backupPasswordTitle
                : StringsEs.backupDecryptTitle,
            style: AppTextStyles.headlineSmall.copyWith(
              color: isDark ? Colors.white : AppColors.onSurface,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
      content: SizedBox(
        width: 300,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.isExport
                    ? StringsEs.backupPasswordDesc
                    : StringsEs.backupDecryptDesc,
                style: AppTextStyles.bodySmall.copyWith(
                  color: isDark ? AppColors.darkOnSurfaceVariant : AppColors.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              // Password Field
              TextFormField(
                controller: _passwordController,
                obscureText: _obscureText,
                style: TextStyle(
                  color: isDark ? Colors.white : AppColors.onSurface,
                ),
                decoration: InputDecoration(
                  labelText: StringsEs.backupPasswordLabel,
                  labelStyle: TextStyle(
                    color: isDark ? AppColors.darkOnSurfaceVariant : AppColors.onSurfaceVariant,
                  ),
                  prefixIcon: Icon(
                    Icons.vpn_key_rounded,
                    color: isDark ? AppColors.darkPrimary : AppColors.primary,
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureText ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                      color: isDark ? AppColors.darkOnSurfaceVariant : AppColors.onSurfaceVariant,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscureText = !_obscureText;
                      });
                    },
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: isDark ? AppColors.darkCardBorder : AppColors.primary.withValues(alpha: 0.3),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: primaryColor, width: 2),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return StringsEs.backupPasswordEmpty;
                  }
                  if (widget.isExport && value.length < 8) {
                    return StringsEs.backupPasswordHint;
                  }
                  return null;
                },
              ),
              if (widget.isExport) ...[
                const SizedBox(height: 16),
                // Confirm Password Field
                TextFormField(
                  controller: _confirmController,
                  obscureText: _obscureText,
                  style: TextStyle(
                    color: isDark ? Colors.white : AppColors.onSurface,
                  ),
                  decoration: InputDecoration(
                    labelText: StringsEs.backupPasswordConfirm,
                    labelStyle: TextStyle(
                      color: isDark ? AppColors.darkOnSurfaceVariant : AppColors.onSurfaceVariant,
                    ),
                    prefixIcon: Icon(
                      Icons.check_circle_outline_rounded,
                      color: isDark ? AppColors.darkPrimary : AppColors.primary,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: isDark ? AppColors.darkCardBorder : AppColors.primary.withValues(alpha: 0.3),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: primaryColor, width: 2),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return StringsEs.backupPasswordEmpty;
                    }
                    if (value != _passwordController.text) {
                      return StringsEs.backupPasswordMismatch;
                    }
                    return null;
                  },
                ),
              ],
            ],
          ),
        ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            StringsEs.passwordCancel,
            style: TextStyle(
              color: isDark ? AppColors.darkOnSurfaceVariant : AppColors.onSurfaceVariant,
            ),
          ),
        ),
        FilledButton.tonal(
          onPressed: _submit,
          style: FilledButton.styleFrom(
            backgroundColor: isDark ? AppColors.darkPrimary.withValues(alpha: 0.2) : AppColors.primaryLight,
            foregroundColor: primaryColor,
          ),
          child: Text(
            widget.isExport ? StringsEs.backupExport : StringsEs.backupImport,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
