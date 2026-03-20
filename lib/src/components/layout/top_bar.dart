import 'package:flutter/material.dart';
import 'package:semesta/public/extensions/context_extension.dart';

class TopBar extends StatelessWidget implements PreferredSizeWidget {
  final Widget? start, middle, end;
  final Color? color;
  final double toolbar;
  final double? startWidth;
  final bool centered, lined;
  final PreferredSizeWidget? bottom;
  final Widget? flexible;
  const TopBar({
    super.key,
    this.start,
    this.middle,
    this.end,
    this.bottom,
    this.color,
    this.toolbar = kToolbarHeight,
    this.centered = true,
    this.flexible,
    this.lined = true,
    this.startWidth,
  });

  @override
  Widget build(BuildContext context) => AppBar(
    title: middle,
    leading: start,
    actions: [?end],
    bottom: bottom,
    elevation: 0,
    centerTitle: centered,
    toolbarHeight: toolbar,
    flexibleSpace: flexible,
    leadingWidth: startWidth,
    scrolledUnderElevation: 0,
    animateColor: true,
    shape: lined
        ? LinearBorder.bottom(side: BorderSide(width: .2, color: context.hint))
        : null,
    actionsPadding: EdgeInsets.only(right: 6),
    surfaceTintColor: Colors.transparent,
    backgroundColor: color ?? context.scaffold,
  );

  @override
  Size get preferredSize => Size.fromHeight(toolbar);
}
