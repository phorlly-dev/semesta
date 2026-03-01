import 'package:flutter/material.dart';
import 'package:semesta/public/extensions/context_extension.dart';

class StackedOverlap extends StatelessWidget {
  final StackFit fit;
  final Widget? firstChild, nextChild;
  final List<Widget> children;
  final Clip clip;
  final AlignmentGeometry alignment;
  const StackedOverlap({
    super.key,
    this.nextChild,
    this.firstChild,
    this.children = const [],
    this.fit = StackFit.loose,
    this.alignment = AlignmentDirectional.topStart,
    this.clip = Clip.hardEdge,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: fit,
      clipBehavior: clip,
      alignment: alignment,
      children: [
        if (firstChild.notNil) Positioned.fill(child: firstChild!),
        ?nextChild,
        ...children,
      ],
    );
  }
}
