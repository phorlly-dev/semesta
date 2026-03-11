import 'package:flutter/material.dart';
import 'package:semesta/public/extensions/context_extension.dart';

class BreakSection extends StatelessWidget {
  final double height, bold;
  final double opacity;
  final Color? color;
  const BreakSection({
    super.key,
    this.height = 6,
    this.bold = .6,
    this.opacity = .24,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: height,
      thickness: bold,
      color: color ?? context.divider.withValues(alpha: opacity),
    );
  }
}
