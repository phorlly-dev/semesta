import 'package:flutter/material.dart';
import 'package:semesta/public/extensions/controller_extension.dart';
import 'package:semesta/public/helpers/feed_view.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/public/helpers/utils_helper.dart';
import 'package:semesta/public/utils/type_def.dart';
import 'package:semesta/src/components/global/cached_tab.dart';
import 'package:semesta/src/components/global/feed_threaded.dart';

class UserCommentsTab extends StatelessWidget {
  final String _uid;
  const UserCommentsTab(this._uid, {super.key});

  Waits<FeedView> _data([int size = 20]) {
    return pctrl.combineFeeds(_uid, size: size);
  }

  @override
  Widget build(BuildContext _) {
    final key = getKey(id: _uid, screen: Screen.comment);
    final state = pctrl.statesFor(key);
    return CachedTab(
      controller: pctrl,
      cache: state,
      message: "There's no replies yet.",
      onInit: _data,
      onMore: _data,
      onRefresh: () {
        final meta = pctrl.metaFor(key);
        if (meta.dirty) {
          state.clear();
          meta.dirty = false;
        }

        return _data(100);
      },
      builder: (item) => FeedThreaded(item, profiled: true),
    );
  }
}
