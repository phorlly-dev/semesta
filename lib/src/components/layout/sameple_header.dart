import 'package:flutter/material.dart';
import 'package:semesta/src/widgets/extra/direction_x.dart';
import 'package:semesta/src/widgets/extra/direction_y.dart';

class SamepleHeader extends StatelessWidget {
  final Widget leading;
  final double spacing;
  final List<Widget> actions, children;
  final EdgeInsetsGeometry? padding, margin;
  const SamepleHeader({
    super.key,
    this.padding,
    this.spacing = 16,
    required this.leading,
    this.actions = const [],
    this.children = const [],
    this.margin,
  });

  @override
  Widget build(BuildContext _) => DirectionX(
    margin: margin,
    padding: padding ?? EdgeInsets.only(left: spacing, right: spacing * .5),
    children: [
      leading,
      SizedBox(width: spacing * .5),

      Expanded(
        child: DirectionY(size: MainAxisSize.min, children: children),
      ),

      DirectionX(crossAlignment: CrossAxisAlignment.center, children: actions),
    ],
  );
}
