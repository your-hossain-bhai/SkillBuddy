import 'package:flutter/material.dart';
import 'package:skillbridge_ai/app/theme/skillbridge_theme.dart';

/// Reusable glassmorphic surface card with optional glowing top accent strip.
class SkillBridgeCard extends StatelessWidget {
  const SkillBridgeCard({
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(20),
    this.topAccentColor,
    this.borderColor = SkillBridgeColors.borderGlass,
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color? topAccentColor;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: SkillBridgeColors.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (topAccentColor != null)
                Container(
                  height: 3,
                  decoration: BoxDecoration(
                    color: topAccentColor,
                    boxShadow: [
                      BoxShadow(
                        color: topAccentColor!.withOpacity(0.6),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                ),
              Padding(
                padding: padding,
                child: child,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
