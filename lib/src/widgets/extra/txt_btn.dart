import 'package:flutter/material.dart';
import 'package:semesta/public/extensions/context_extension.dart';

class TxtBtn extends StatelessWidget {
  final String _label;
  final Color? color;
  final VoidCallback? onClick, onLongPress, onDoubleClick;
  const TxtBtn(
    this._label, {
    super.key,
    this.onClick,
    this.onLongPress,
    this.onDoubleClick,
    this.color,
  });

  @override
  Widget build(BuildContext ctx) => GestureDetector(
    onTap: onClick,
    onLongPress: onLongPress,
    onDoubleTap: onDoubleClick,
    child: Text(_label, style: ctx.ll?.copyWith(color: color ?? ctx.outline)),
  );
}
