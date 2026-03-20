import 'package:flutter/material.dart';
import 'package:semesta/public/extensions/context_extension.dart';
import 'package:semesta/public/helpers/feed_view.dart';
import 'package:semesta/public/helpers/params_helper.dart';
import 'package:semesta/src/widgets/extra/rolling_counter.dart';
import 'package:semesta/src/widgets/main/animated.dart';
import 'package:semesta/src/widgets/extra/d_x.dart';

class AnimatedCount extends StatelessWidget {
  final int _value;
  final FeedKind kind;
  final VoidCallback? onTap;
  final double space;
  final Color? color;
  final bool detailed;
  const AnimatedCount(
    this._value, {
    super.key,
    this.kind = FeedKind.post,
    this.onTap,
    this.space = 4.6,
    this.color,
    this.detailed = false,
  });

  @override
  Widget build(BuildContext context) {
    final state = CountState.render(_value, kind);
    if (state.value > 0) {
      return Animated(
        onTap: onTap,
        child: DX(
          spacing: space,
          children: [
            RollingCounter(
              state.value,
              detailed: detailed,
              color: context.onSurface,
              bold: context.fw6,
            ),
            Text(
              state.key,
              style: TextStyle(
                color: color ?? context.outline,
                fontWeight: context.fw5,
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }
}
