import 'package:flutter/material.dart';
import 'package:semesta/public/extensions/context_extension.dart';
import 'package:semesta/src/widgets/extra/d_y.dart';
import 'package:semesta/src/widgets/extra/animated_loader.dart';

class BlockOverlay extends StatelessWidget {
  final String _title;
  const BlockOverlay(this._title, {super.key});

  @override
  Widget build(BuildContext context) => AbsorbPointer(
    child: DY(
      alignment: Alignment.center,
      size: MainAxisSize.min,
      color: Colors.black.withValues(alpha: .8),
      mainAlignment: MainAxisAlignment.center,
      crossAlignment: CrossAxisAlignment.center,
      children: [
        const AnimatedLoader(color: Colors.white, cupertino: true),
        const SizedBox(height: 16),

        Text(
          '$_title...',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            decoration: TextDecoration.none, // ❌ remove underline
            fontWeight: context.fw6,
          ),
        ),
      ],
    ),
  );
}
