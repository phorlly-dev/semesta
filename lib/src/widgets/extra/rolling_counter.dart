import 'package:flutter/material.dart';
import 'package:semesta/public/extensions/context_extension.dart';
import 'package:semesta/public/extensions/integer_extension.dart';
import 'package:semesta/src/widgets/extra/d_x.dart';

class RollingCounter extends StatelessWidget {
  final int value;
  final double size;
  final Color? color;
  final bool detailed;
  final FontWeight? bold;
  const RollingCounter(
    this.value, {
    super.key,
    this.size = 14,
    this.color,
    this.detailed = false,
    this.bold,
  });

  @override
  Widget build(BuildContext context) {
    final chars = value.charsOf(detailed);
    return DX(
      size: MainAxisSize.min,
      children: [
        for (var i = 0; i < chars.length; i++)
          _Digit(
            chars[i],
            size: size,
            color: color ?? context.hint,
            key: ValueKey(i),
            bold: bold ?? context.fw5,
          ),
      ],
    );
  }
}

class _Digit extends StatefulWidget {
  final String _value;
  final double size;
  final Color color;
  final FontWeight bold;
  const _Digit(
    this._value, {
    super.key,
    required this.size,
    required this.color,
    required this.bold,
  });

  @override
  State<_Digit> createState() => _DigitYState();
}

class _DigitYState extends State<_Digit> {
  bool _did = false;

  @override
  void didUpdateWidget(covariant _Digit oldWidget) {
    super.didUpdateWidget(oldWidget);
    setState(() => _did = widget._value != oldWidget._value);
  }

  @override
  Widget build(BuildContext _) => AnimatedSwitcher(
    switchInCurve: Curves.easeOut,
    switchOutCurve: Curves.easeIn,
    duration: const Duration(milliseconds: 360),
    transitionBuilder: (child, animation) {
      final slide = Tween<Offset>(
        begin: Offset(0, _did ? 1 : -1),
        end: Offset.zero,
      ).animate(animation);

      return ClipRect(
        child: SlideTransition(position: slide, child: child),
      );
    },
    child: Text(
      widget._value,
      key: ValueKey(widget._value),
      style: TextStyle(
        color: widget.color,
        fontSize: widget.size,
        fontWeight: widget.bold,
      ),
    ),
  );
}
