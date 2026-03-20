import 'package:flutter/material.dart';

class DX extends StatelessWidget {
  final double spacing;
  final List<Widget> children;
  final MainAxisSize size;
  final Decoration? decoration;
  final EdgeInsetsGeometry? padding, margin;
  final AlignmentGeometry? alignment;
  final MainAxisAlignment mainAlignment;
  final CrossAxisAlignment crossAlignment;
  const DX({
    super.key,
    this.padding,
    this.margin,
    this.alignment,
    this.decoration,
    this.spacing = 0.0,
    this.children = const [],
    this.size = MainAxisSize.max,
    this.mainAlignment = MainAxisAlignment.start,
    this.crossAlignment = CrossAxisAlignment.start,
  });

  @override
  Widget build(BuildContext _) => Container(
    margin: margin,
    padding: padding,
    alignment: alignment,
    decoration: decoration,
    child: Row(
      spacing: spacing,
      mainAxisSize: size,
      mainAxisAlignment: mainAlignment,
      crossAxisAlignment: crossAlignment,
      children: children,
    ),
  );
}
