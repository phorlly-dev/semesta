import 'package:flutter/material.dart';
import 'package:semesta/public/extensions/context_extension.dart';

class EmptyData extends StatelessWidget {
  final String _message;
  const EmptyData(this._message, {super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Wrap(
        runSpacing: 6,
        direction: Axis.vertical,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text("Empty", style: context.texts.titleMedium),
          Text(
            _message,
            style: context.bl?.copyWith(fontWeight: FontWeight.w400),
          ),
        ],
      ),
    );
  }
}
