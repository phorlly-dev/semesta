import 'package:flutter/material.dart';
import 'package:semesta/public/helpers/feed_view.dart';
import 'package:semesta/src/components/info/commented_context.dart';
import 'feed_threaded.dart';

class FeedRefernece extends StatelessWidget {
  final FeedView _view;
  final bool profiled;
  const FeedRefernece(this._view, {super.key, this.profiled = false});

  @override
  Widget build(BuildContext _) {
    return FeedThreaded(
      _view,
      profiled: profiled,
      style: RenderStyle.reference,
    );
  }
}
