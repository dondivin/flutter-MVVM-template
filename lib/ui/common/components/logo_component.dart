import 'package:flutter/material.dart';

class LogoComponent extends StatelessWidget {
  final String assetPath;
  final double width;
  final double? height;

  const LogoComponent({
    super.key,
    this.assetPath = 'assets/images/logo.png',
    this.width = 150,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      assetPath,
      width: width,
      height: height,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => Icon(
        Icons.rocket_launch_rounded,
        size: width * 0.6,
        color: Theme.of(context).primaryColor,
      ),
    );
  }
}
