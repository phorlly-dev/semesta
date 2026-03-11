import 'package:flutter/material.dart';

typedef DBuilder = Widget Function(double min, double max, double shrink);

class SamepleDelegate extends SliverPersistentHeaderDelegate {
  final bool rebuild;
  final double min, max;
  final DBuilder builder;
  const SamepleDelegate({
    this.rebuild = false,
    this.min = kToolbarHeight,
    this.max = kToolbarHeight,
    required this.builder,
  });

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => builder.call(minExtent, maxExtent, shrinkOffset);

  @override
  double get minExtent => min;

  @override
  double get maxExtent => max;

  @override
  bool shouldRebuild(covariant SamepleDelegate oldDelegate) => rebuild;
}
