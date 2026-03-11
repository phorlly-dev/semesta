import 'package:flutter/material.dart';
import 'package:semesta/public/utils/sameple_delegate.dart';

class HeaderPinable extends StatelessWidget {
  final double expanded;
  final double collapsed;
  final DBuilder builder;
  final bool pinned, floating, rebuildable;
  const HeaderPinable({
    super.key,
    this.pinned = false,
    this.floating = false,
    this.rebuildable = false,
    this.expanded = kToolbarHeight,
    this.collapsed = kToolbarHeight,
    required this.builder,
  });

  @override
  Widget build(BuildContext _) => SliverPersistentHeader(
    pinned: pinned,
    floating: floating,
    delegate: SamepleDelegate(
      min: collapsed,
      max: expanded,
      rebuild: rebuildable,
      builder: builder,
    ),
  );
}
