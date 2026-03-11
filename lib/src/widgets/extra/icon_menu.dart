import 'package:flutter/material.dart';
import 'package:semesta/public/extensions/context_extension.dart';

class IconMenu extends StatelessWidget {
  final double size;
  final IconData icon;
  final VoidCallback? onClick, onLongPress;
  const IconMenu({
    super.key,
    this.size = 20,
    this.onClick,
    this.icon = Icons.more_vert_outlined,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(32),
      onTap: onClick,
      onLongPress: onLongPress,
      child: Icon(icon, size: size, color: context.outline),
    );
  }
}
