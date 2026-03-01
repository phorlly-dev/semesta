import 'package:flutter/material.dart';
import 'package:semesta/public/utils/type_def.dart';

class NestedScrollable extends StatelessWidget {
  final Widget child;
  final bool floating, reverse, scrollable;
  final Axis direction;
  final ScrollController? scroller;
  final Defo<bool, List<Widget>> builder;
  const NestedScrollable({
    super.key,
    required this.child,
    required this.builder,
    this.scroller,
    this.floating = false,
    this.direction = Axis.vertical,
    this.reverse = false,
    this.scrollable = true,
  });

  @override
  Widget build(BuildContext context) {
    return NestedScrollView(
      body: child,
      reverse: reverse,
      controller: scroller,
      scrollDirection: direction,
      floatHeaderSlivers: floating,
      physics: scrollable
          ? const AlwaysScrollableScrollPhysics()
          : const NeverScrollableScrollPhysics(),
      headerSliverBuilder: (_, innerBox) => builder.call(innerBox),
    );
  }
}
