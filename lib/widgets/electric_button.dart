import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

enum ButtonVariant { primary, danger, warning, secondary }

/// High-contrast tactile action button conforming to the Ufikile design language.
class ElectricButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final ButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final bool isFullWidth;

  const ElectricButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = ButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.isFullWidth = true,
  });

  Color _getBackgroundColor() {
    switch (variant) {
      case ButtonVariant.primary:
        return AppColors.electricLime;
      case ButtonVariant.danger:
        return AppColors.vividCrimson;
      case ButtonVariant.warning:
        return AppColors.warmAmber;
      case ButtonVariant.secondary:
        return AppColors.cardSurfaceLight;
    }
  }

  Color _getForegroundColor() {
    switch (variant) {
      case ButtonVariant.primary:
      case ButtonVariant.warning:
        return AppColors.pitchBlack;
      case ButtonVariant.danger:
      case ButtonVariant.secondary:
        return AppColors.textPrimary;
    }
  }

  Color? _getBorderColor() {
    if (variant == ButtonVariant.secondary) {
      return AppColors.borderOutline;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = _getBackgroundColor();
    final fgColor = _getForegroundColor();
    final borderColor = _getBorderColor();

    Widget buttonChild;

    if (isLoading) {
      buttonChild = SizedBox(
        height: 22,
        width: 22,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          valueColor: AlwaysStoppedAnimation<Color>(fgColor),
        ),
      );
    } else if (icon != null) {
      buttonChild = Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: fgColor, size: 20),
          const SizedBox(width: 10),
          Text(label),
        ],
      );
    } else {
      buttonChild = Text(label);
    }

    final buttonStyle = ElevatedButton.styleFrom(
      backgroundColor: bgColor,
      foregroundColor: fgColor,
      disabledBackgroundColor: bgColor.withValues(alpha: 0.4),
      disabledForegroundColor: fgColor.withValues(alpha: 0.4),
      elevation: 0,
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: borderColor != null
            ? BorderSide(color: borderColor, width: 1.5)
            : BorderSide.none,
      ),
      textStyle: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        letterSpacing: 0.3,
      ),
    );

    return SizedBox(
      width: isFullWidth ? double.infinity : null,
      height: 58,
      child: ElevatedButton(
        style: buttonStyle,
        onPressed: isLoading ? null : onPressed,
        child: buttonChild,
      ),
    );
  }
}
