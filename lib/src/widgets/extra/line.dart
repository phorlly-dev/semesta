import 'package:flutter/material.dart';
import 'package:semesta/public/extensions/context_extension.dart';

class Line extends StatelessWidget {
  final double height, bold;
  final Color? color;
  final double opacity;
  final EdgeInsetsGeometry? padding;
  const Line({
    super.key,
    this.height = 6,
    this.bold = .6,
    this.opacity = .24,
    this.color,
    this.padding,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: padding ?? EdgeInsetsGeometry.zero,
    child: Divider(
      height: height,
      thickness: bold,
      color: color ?? context.divider.withValues(alpha: opacity),
    ),
  );
}
