import 'package:flutter/material.dart';
import 'package:semesta/public/extensions/context_extension.dart';

class TopBarSliver extends StatelessWidget implements PreferredSizeWidget {
  final double toolbar;
  final double? expanded;
  final bool snap, floating, pinned, lined, centered;
  final Widget? start, middle, end, flexible;
  final PreferredSizeWidget? bottom;
  final Color? background;
  const TopBarSliver({
    super.key,
    this.toolbar = kToolbarHeight,
    this.snap = false,
    this.floating = false,
    this.centered = true,
    this.pinned = false,
    this.start,
    this.middle,
    this.end,
    this.flexible,
    this.bottom,
    this.expanded,
    this.background,
    this.lined = true,
  });

  @override
  Widget build(BuildContext context) => SliverAppBar(
    leading: start,
    title: middle,
    actions: [?end],
    snap: snap,
    pinned: pinned,
    floating: floating,
    centerTitle: centered,
    flexibleSpace: flexible,
    elevation: 0,
    bottom: bottom,
    toolbarHeight: toolbar,
    expandedHeight: expanded,
    scrolledUnderElevation: 0,
    shape: lined
        ? LinearBorder.bottom(side: BorderSide(width: .2, color: context.hint))
        : null,
    surfaceTintColor: Colors.transparent,
    actionsPadding: EdgeInsets.only(right: 6),
    backgroundColor: background ?? context.card,
  );

  @override
  Size get preferredSize => Size.fromHeight(expanded ?? toolbar);
}
