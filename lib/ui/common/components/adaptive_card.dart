import 'package:flutter/material.dart';
import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:template_project/app/app.locator.dart';
import 'package:template_project/ui/common/utils/app_enums.dart';
import 'package:template_project/ui/services/theme_service.dart';

/// A card that renders as a [Neumorphic] widget when the active style
/// is [AppStyle.neumorphic], or as a Material 3 [Card] otherwise.
///
/// Usage is the same regardless of the active theme — just wrap your
/// content with [AdaptiveCard] and it adapts automatically.
class AdaptiveCard extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  /// Neumorphic-specific
  final double depth;
  final double intensity;

  /// Material-specific
  final double elevation;

  const AdaptiveCard({
    super.key,
    required this.child,
    this.borderRadius = 12,
    this.padding,
    this.onTap,
    this.depth = 2,
    this.intensity = 0.6,
    this.elevation = 2,
  });

  @override
  Widget build(BuildContext context) {
    final isNeumorphic = locator<ThemeService>().isNeumorphic;

    if (isNeumorphic) {
      return Neumorphic(
        style: NeumorphicStyle(
          depth: depth,
          intensity: intensity,
          boxShape: NeumorphicBoxShape.roundRect(
            BorderRadius.circular(borderRadius),
          ),
        ),
        child: _tappable(child),
      );
    }

    return Card(
      elevation: elevation,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: _tappable(
        padding != null ? Padding(padding: padding!, child: child) : child,
      ),
    );
  }

  Widget _tappable(Widget inner) {
    if (onTap == null) {
      return padding != null && locator<ThemeService>().isNeumorphic
          ? Padding(padding: padding!, child: inner)
          : inner;
    }
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(borderRadius),
      child: padding != null ? Padding(padding: padding!, child: inner) : inner,
    );
  }
}
