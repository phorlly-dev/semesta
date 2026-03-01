import 'package:flutter/material.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/public/mixins/repository_mixin.dart';
import 'package:semesta/public/helpers/utils_helper.dart';
import 'package:semesta/src/components/global/cached_tab.dart';
import 'package:semesta/src/components/global/feed_refernece.dart';

class CommentsListView extends StatelessWidget {
  final String _pid;
  final List<Widget> children;
  const CommentsListView(this._pid, {super.key, this.children = const []});

  @override
  Widget build(BuildContext context) {
    final key = getKey(id: _pid, screen: Screen.detail);
    return CachedTab(
      keyId: key,
      controller: pctrl,
      onInit: () => pctrl.loadPostComments(_pid),
      message: "There's no replies yet.",
      cache: pctrl.stateFor(key),
      onMore: () => pctrl.loadPostComments(_pid, QueryMode.next),
      builder: (item) => SyncFeedRefernece(item),
      children: children,
    );
  }
}
