import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';

enum AppButtonVariant { primary, secondary, outline, ghost, danger }

enum AppButtonSize { sm, md, lg }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.isFullWidth = true,
    this.icon,
    this.size = AppButtonSize.md,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading;
  final bool isFullWidth;
  final IconData? icon;
  final AppButtonSize size;

  @override
  Widget build(BuildContext context) {
    final style = _resolveStyle();
    final content = isLoading
        ? SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: _loaderColor(),
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: _iconSize()),
                const SizedBox(width: 8),
              ],
              Text(label),
            ],
          );

    final button = switch (variant) {
      AppButtonVariant.primary || AppButtonVariant.danger => ElevatedButton(
          onPressed: isLoading ? null : onPressed,
          style: style,
          child: content,
        ),
      AppButtonVariant.secondary => ElevatedButton(
          onPressed: isLoading ? null : onPressed,
          style: style,
          child: content,
        ),
      AppButtonVariant.outline => OutlinedButton(
          onPressed: isLoading ? null : onPressed,
          style: style,
          child: content,
        ),
      AppButtonVariant.ghost => TextButton(
          onPressed: isLoading ? null : onPressed,
          style: style,
          child: content,
        ),
    };

    return isFullWidth ? SizedBox(width: double.infinity, child: button) : button;
  }

  ButtonStyle _resolveStyle() {
    final height = switch (size) {
      AppButtonSize.sm => 44.0,
      AppButtonSize.md => 56.0,
      AppButtonSize.lg => 60.0,
    };
    final padding = EdgeInsets.symmetric(
      horizontal: size == AppButtonSize.sm ? 16 : 24,
      vertical: 0,
    );

    return switch (variant) {
      AppButtonVariant.primary => ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: Size(0, height),
          padding: padding,
          shape: RoundedRectangleBorder(borderRadius: AppRadius.button),
          textStyle: TextStyle(fontSize: _fontSize(), fontWeight: FontWeight.w600),
        ),
      AppButtonVariant.secondary => ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryLight,
          foregroundColor: AppColors.primary,
          elevation: 0,
          minimumSize: Size(0, height),
          padding: padding,
          shape: RoundedRectangleBorder(borderRadius: AppRadius.button),
          textStyle: TextStyle(fontSize: _fontSize(), fontWeight: FontWeight.w600),
        ),
      AppButtonVariant.outline => OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          minimumSize: Size(0, height),
          side: const BorderSide(color: AppColors.primary, width: 1.5),
          padding: padding,
          shape: RoundedRectangleBorder(borderRadius: AppRadius.button),
          textStyle: TextStyle(fontSize: _fontSize(), fontWeight: FontWeight.w600),
        ),
      AppButtonVariant.ghost => TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          minimumSize: Size(0, height),
          padding: padding,
          shape: RoundedRectangleBorder(borderRadius: AppRadius.button),
          textStyle: TextStyle(fontSize: _fontSize(), fontWeight: FontWeight.w600),
        ),
      AppButtonVariant.danger => ElevatedButton.styleFrom(
          backgroundColor: AppColors.error,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: Size(0, height),
          padding: padding,
          shape: RoundedRectangleBorder(borderRadius: AppRadius.button),
          textStyle: TextStyle(fontSize: _fontSize(), fontWeight: FontWeight.w600),
        ),
    };
  }

  Color _loaderColor() => switch (variant) {
        AppButtonVariant.primary || AppButtonVariant.danger => Colors.white,
        _ => AppColors.primary,
      };

  double _fontSize() => switch (size) {
        AppButtonSize.sm => 14,
        AppButtonSize.md => 16,
        AppButtonSize.lg => 17,
      };

  double _iconSize() => switch (size) {
        AppButtonSize.sm => 16,
        AppButtonSize.md => 20,
        AppButtonSize.lg => 22,
      };
}
