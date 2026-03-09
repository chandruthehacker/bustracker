import 'dart:ui';
import 'package:flutter/material.dart';

class GlassmorphicContainer extends StatelessWidget {
  final Widget child;
  // Use null to mean "wrap content" — pass an explicit value for fixed sizes
  final double? width;
  final double? height;
  final double borderRadius;
  final double blur;
  final EdgeInsetsGeometry padding;
  final Color? baseColor;

  const GlassmorphicContainer({
    super.key,
    required this.child,
    this.width = double.infinity, // stretch horizontally by default
    this.height,                  // wrap content vertically by default
    this.borderRadius = 20.0,
    this.blur = 10.0,
    this.padding = const EdgeInsets.all(16.0),
    this.baseColor,
  });

  @override
  Widget build(BuildContext context) {
    final modeColor =
        baseColor ??
        (Theme.of(context).brightness == Brightness.dark
            ? Colors.black
            : Colors.white);

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          width: width,
          height: height,
          padding: padding,
          decoration: BoxDecoration(
            color: modeColor.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(
              color: modeColor.withValues(alpha: 0.2),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 10,
                spreadRadius: 1,
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}
