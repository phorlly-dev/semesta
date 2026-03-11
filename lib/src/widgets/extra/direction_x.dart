import 'package:flutter/material.dart';

class DirectionX extends StatelessWidget {
  final double spacing;
  final List<Widget> children;
  final MainAxisSize size;
  final EdgeInsetsGeometry? padding, margin;
  final AlignmentGeometry? alignment;
  final MainAxisAlignment mainAlignment;
  final CrossAxisAlignment crossAlignment;
  const DirectionX({
    super.key,
    this.padding,
    this.margin,
    this.alignment,
    this.spacing = 0.0,
    this.children = const [],
    this.size = MainAxisSize.max,
    this.mainAlignment = MainAxisAlignment.start,
    this.crossAlignment = CrossAxisAlignment.start,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: padding,
      alignment: alignment,
      child: Row(
        spacing: spacing,
        mainAxisSize: size,
        mainAxisAlignment: mainAlignment,
        crossAxisAlignment: crossAlignment,
        children: children,
      ),
    );
  }
}
