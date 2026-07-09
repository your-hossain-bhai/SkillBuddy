import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:skillbridge_ai/app/theme/skillbridge_theme.dart';

enum SkillBridgeButtonVariant { primary, bdappsPay, secondary, ghost }

/// Atomic design button with micro-press scale animations and bdapps branding.
class SkillBridgeButton extends StatelessWidget {
  const SkillBridgeButton({
    required this.label,
    required this.onPressed,
    this.variant = SkillBridgeButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final SkillBridgeButtonVariant variant;
  final IconData? icon;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    Color fillColor;
    Color borderColor;
    Color textColor;
    List<BoxShadow> shadows = [];

    switch (variant) {
      case SkillBridgeButtonVariant.primary:
        fillColor = SkillBridgeColors.accentIndigo;
        borderColor = Colors.transparent;
        textColor = Colors.white;
        shadows = [
          BoxShadow(
            color: SkillBridgeColors.accentIndigoGlow,
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ];
        break;
      case SkillBridgeButtonVariant.bdappsPay:
        fillColor = SkillBridgeColors.bdappsEmerald;
        borderColor = Colors.white.withOpacity(0.3);
        textColor = Colors.white;
        shadows = [
          BoxShadow(
            color: SkillBridgeColors.bdappsEmeraldGlow,
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ];
        break;
      case SkillBridgeButtonVariant.secondary:
        fillColor = Colors.transparent;
        borderColor = SkillBridgeColors.borderGlass;
        textColor = SkillBridgeColors.textPrimary;
        break;
      case SkillBridgeButtonVariant.ghost:
        fillColor = Colors.transparent;
        borderColor = Colors.transparent;
        textColor = SkillBridgeColors.textSecondary;
        break;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      decoration: BoxDecoration(
        color: onPressed == null ? SkillBridgeColors.surfaceCard : fillColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 1),
        boxShadow: onPressed == null ? [] : shadows,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onPressed: isLoading ? null : onPressed,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isLoading)
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                else if (icon != null) ...[
                  Icon(icon, size: 18, color: textColor),
                  const SizedBox(width: 8),
                ],
                if (!isLoading)
                  Text(
                    label,
                    style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ).animate().scale(
          duration: 100.ms,
          end: const Offset(0.98, 0.98),
          curve: Curves.easeInOut,
        );
  }
}
