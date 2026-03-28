import 'package:flutter/material.dart';
import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:template_project/app/app.locator.dart';
import 'package:template_project/ui/services/theme_service.dart';

bool get isNeumorphicStyle => locator<ThemeService>().isNeumorphic;

Color adaptiveBackground(BuildContext context) {
  if (isNeumorphicStyle) {
    return NeumorphicTheme.currentTheme(context).baseColor;
  }
  return Theme.of(context).colorScheme.surface;
}

Color adaptiveAccent(BuildContext context) {
  if (isNeumorphicStyle) {
    return NeumorphicTheme.accentColor(context);
  }
  return Theme.of(context).colorScheme.primary;
}

/// Drop-in replacement for `Neumorphic(...)`. In neumorphic mode it
/// renders the real Neumorphic widget; in material mode it renders a
/// Material [Card].
class AdaptiveNeu extends StatelessWidget {
  final Widget child;
  final NeumorphicStyle? style;
  final EdgeInsets? padding;
  final double materialElevation;
  final double materialBorderRadius;

  const AdaptiveNeu({
    super.key,
    required this.child,
    this.style,
    this.padding,
    this.materialElevation = 1,
    this.materialBorderRadius = 12,
  });

  @override
  Widget build(BuildContext context) {
    if (isNeumorphicStyle) {
      return Neumorphic(
        style: style ?? const NeumorphicStyle(),
        padding: padding ?? EdgeInsets.zero,
        child: child,
      );
    }

    final wrapped = padding != null
        ? Padding(padding: padding!, child: child)
        : child;

    return Card(
      elevation: materialElevation,
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(materialBorderRadius),
      ),
      child: wrapped,
    );
  }
}

/// Drop-in replacement for `NeumorphicButton(...)`.
class AdaptiveNeuButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final NeumorphicStyle? style;
  final EdgeInsets? padding;
  final double materialBorderRadius;

  const AdaptiveNeuButton({
    super.key,
    this.onPressed,
    required this.child,
    this.style,
    this.padding,
    this.materialBorderRadius = 12,
  });

  @override
  Widget build(BuildContext context) {
    if (isNeumorphicStyle) {
      return NeumorphicButton(
        onPressed: onPressed ?? () {},
        style: style ?? const NeumorphicStyle(),
        padding: padding ?? EdgeInsets.zero,
        child: child,
      );
    }

    final color = style?.color ?? Theme.of(context).colorScheme.surface;
    return Material(
      color: color,
      elevation: 2,
      borderRadius: BorderRadius.circular(materialBorderRadius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(materialBorderRadius),
        child: padding != null
            ? Padding(padding: padding!, child: child)
            : child,
      ),
    );
  }
}
