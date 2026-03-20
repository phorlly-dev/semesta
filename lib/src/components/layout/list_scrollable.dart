import 'package:flutter/material.dart';
import 'package:semesta/src/components/layout/_page.dart';

class ListScrollable extends StatelessWidget {
  final bool reverse, scrollable, hasParent;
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
    this.hasParent = false,
  });

  @override
  Widget build(BuildContext _) {
    final content = Container(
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

    if (hasParent) return PageLayout(content: content);

    return content;
  }
}
