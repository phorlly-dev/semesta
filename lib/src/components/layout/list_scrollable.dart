import 'package:flutter/material.dart';

class ListScrollable extends StatelessWidget {
  final bool reverse, scrollable;
  final List<Widget> children;
  final ScrollController? controller;
  final EdgeInsetsGeometry? padding, margin;
  final Axis direction;
  const ListScrollable({
    super.key,
    this.margin,
    this.padding,
    this.reverse = false,
    this.scrollable = true,
    this.controller,
    this.children = const [],
    this.direction = Axis.vertical,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      margin: margin,
      child: CustomScrollView(
        reverse: reverse,
        controller: controller,
        scrollDirection: direction,
        physics: scrollable
            ? const AlwaysScrollableScrollPhysics()
            : const NeverScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: children,
      ),
    );
  }
}
