import 'package:flutter/material.dart';

class AppGradients {
  AppGradients._();

  static BoxDecoration primaryGradientBox(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          primaryColor,
          primaryColor.withValues(alpha: 0.7),
        ],
      ),
    );
  }
}
