import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:semesta/src/widgets/extra/d_y.dart';

class DataForm extends StatelessWidget {
  final double spacing;
  final bool scrollable;
  final List<Widget> children;
  final VoidCallback? onInvoke;
  final AutovalidateMode? autovalidate;
  final GlobalKey<FormBuilderState> _key;
  const DataForm(
    this._key, {
    super.key,
    this.spacing = 12,
    this.autovalidate,
    this.children = const [],
    this.scrollable = true,
    this.onInvoke,
  });

  bool get isDesktop =>
      kIsWeb || Platform.isMacOS || Platform.isWindows || Platform.isLinux;

  @override
  Widget build(BuildContext _) {
    final form = FormBuilder(
      key: _key,
      autovalidateMode: autovalidate,
      child: DY(
        spacing: spacing,
        mainAlignment: MainAxisAlignment.center,
        crossAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );

    return SingleChildScrollView(
      physics: scrollable
          ? AlwaysScrollableScrollPhysics()
          : NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: isDesktop
          ? Shortcuts(
              shortcuts: {
                LogicalKeySet(LogicalKeyboardKey.enter): const ActivateIntent(),
              },
              child: Actions(
                actions: {
                  ActivateIntent: CallbackAction(
                    onInvoke: (_) => onInvoke?.call(),
                  ),
                },
                child: form,
              ),
            )
          : form,
    );
  }
}
