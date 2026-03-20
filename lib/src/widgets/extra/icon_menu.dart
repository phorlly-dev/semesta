import 'package:flutter/material.dart';
import 'package:semesta/public/extensions/context_extension.dart';

class IconMenu extends StatelessWidget {
  final double size;
  final IconData icon;
  final Color? color;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onClick, onLongPress;
  const IconMenu({
    super.key,
    this.size = 20,
    this.onClick,
    this.icon = Icons.more_vert_outlined,
    this.onLongPress,
    this.color,
    this.padding,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: padding ?? EdgeInsets.zero,
    child: InkWell(
      borderRadius: BorderRadius.circular(32),
      onTap: onClick,
      onLongPress: onLongPress,
      child: Icon(icon, size: size, color: color ?? context.outline),
    ),
  );
}
