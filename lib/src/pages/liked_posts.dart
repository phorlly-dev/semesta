import 'package:flutter/material.dart';
import 'package:semesta/public/helpers/feed_view.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/public/helpers/utils_helper.dart';
import 'package:semesta/public/utils/type_def.dart';
import 'package:semesta/src/components/layout/_page.dart';
import 'package:semesta/src/components/layout/top_bar.dart';
import 'package:semesta/src/components/global/cached_tab.dart';
import 'package:semesta/src/components/global/feed_refernece.dart';

class LikedPostsPage extends StatelessWidget {
  final String _uid;
  const LikedPostsPage(this._uid, {super.key});

  Waits<FeedView> _data([int size = 20]) {
    return pctrl.loadUserFavorites(_uid, size: size);
  }

  @override
  Widget build(BuildContext _) => PageLayout(
    header: TopBar(middle: Text('Liked', style: TextStyle(fontSize: 20))),
    content: CachedTab(
      controller: pctrl,
      cache: pctrl.statesFor(getKey(id: _uid, screen: Screen.favorite)),
      message: "There's no liked yet.",
      onInit: _data,
      onMore: _data,
      onRefresh: () => _data(100),
      builder: (item) => FeedRefernece(item),
    ),
  );
}
