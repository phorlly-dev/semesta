import 'package:flutter/material.dart';
import 'package:semesta/public/helpers/feed_view.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/public/helpers/utils_helper.dart';
import 'package:semesta/public/utils/type_def.dart';
import 'package:semesta/src/components/global/cached_tab.dart';
import 'package:semesta/src/components/global/feed_refernece.dart';

class CommentsListView extends StatelessWidget {
  final String _pid;
  final List<Widget> children;
  const CommentsListView(this._pid, {super.key, this.children = const []});

  Waits<FeedView> _data() => pctrl.loadPostComments(_pid);

  @override
  Widget build(BuildContext _) {
    final key = getKey(id: _pid, screen: Screen.detail);
    return CachedTab(
      keyId: key,
      controller: pctrl,
      message: "There's no replies yet.",
      cache: pctrl.statesFor(key),
      onInit: _data,
      onMore: _data,
      builder: (item) => FeedRefernece(item),
      children: children,
    );
  }
}
