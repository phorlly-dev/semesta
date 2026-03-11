import 'package:flutter/material.dart';
import 'package:semesta/app/models/status.dart';
import 'package:semesta/public/extensions/context_extension.dart';

class FollowButton extends StatelessWidget {
  final FollowType _type;
  final VoidCallback? onPressed;
  const FollowButton(this._type, {super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    final follow = context.renderedFollow(_type);
    return AnimatedContainer(
      duration: Durations.short3,
      child: FilledButton.tonal(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          backgroundColor: follow.background,
          minimumSize: Size(46, 12),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: _type == FollowType.following
                ? BorderSide(color: context.colors.primaryContainer)
                : BorderSide.none,
          ),
        ),
        child: Text(
          follow.label,
          style: TextStyle(
            color: follow.foreground,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
