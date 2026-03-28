import 'package:flutter/material.dart';
import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:template_project/ui/common/theme/adaptive_helpers.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isDisabled;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final Color? backgroundColor;
  final Color? textColor;
  final double? width;
  final double height;
  final double borderRadius;
  final bool isLoading;

  const CustomButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isDisabled = false,
    this.prefixIcon,
    this.suffixIcon,
    this.backgroundColor,
    this.textColor,
    this.width,
    this.height = 50,
    this.borderRadius = 8.0,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bgColor = backgroundColor ?? theme.primaryColor;
    final fgColor = textColor ?? Colors.white;
    final effectiveOnPressed = (isDisabled || isLoading) ? null : onPressed;

    final content = _buildContent(fgColor);

    if (isNeumorphicStyle) {
      return SizedBox(
        width: width,
        height: height,
        child: NeumorphicButton(
          onPressed: effectiveOnPressed,
          style: NeumorphicStyle(
            depth: isDisabled ? 0 : 4,
            intensity: 0.7,
            boxShape: NeumorphicBoxShape.roundRect(
              BorderRadius.circular(borderRadius),
            ),
            color: isDisabled ? bgColor.withOpacity(0.5) : bgColor,
          ),
          padding: EdgeInsets.zero,
          child: Center(child: content),
        ),
      );
    }

    return SizedBox(
      width: width,
      height: height,
      child: FilledButton(
        onPressed: effectiveOnPressed,
        style: FilledButton.styleFrom(
          backgroundColor: isDisabled ? bgColor.withOpacity(0.5) : bgColor,
          foregroundColor: fgColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          padding: EdgeInsets.zero,
        ),
        child: content,
      ),
    );
  }

  Widget _buildContent(Color fgColor) {
    if (isLoading) {
      return SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          valueColor: AlwaysStoppedAnimation<Color>(fgColor),
        ),
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (prefixIcon != null) ...[prefixIcon!, const SizedBox(width: 8)],
        Text(
          text,
          style: TextStyle(
            color: fgColor,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (suffixIcon != null) ...[const SizedBox(width: 8), suffixIcon!],
      ],
    );
  }
}
