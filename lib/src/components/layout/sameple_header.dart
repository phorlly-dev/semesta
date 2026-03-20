import 'package:flutter/material.dart';
import 'package:semesta/src/widgets/extra/d_x.dart';
import 'package:semesta/src/widgets/extra/d_y.dart';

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
  Widget build(BuildContext _) => DX(
    margin: margin,
    padding: padding ?? EdgeInsets.only(left: spacing, right: spacing * .5),
    children: [
      leading,
      SizedBox(width: spacing * .5),

      Expanded(
        child: DY(size: MainAxisSize.min, children: children),
      ),

      if (actions.isNotEmpty)
        DX(crossAlignment: CrossAxisAlignment.center, children: actions),
    ],
  );
}
