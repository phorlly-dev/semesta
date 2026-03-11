import 'package:flutter/material.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/public/helpers/utils_helper.dart';
import 'package:semesta/src/components/layout/_page.dart';
import 'package:semesta/src/components/layout/top_bar.dart';
import 'package:semesta/src/components/global/cached_tab.dart';
import 'package:semesta/src/components/global/feed_refernece.dart';

class LikedPostsPage extends StatelessWidget {
  final String _uid;
  const LikedPostsPage(this._uid, {super.key});

  @override
  Widget build(BuildContext _) => PageLayout(
    header: TopBar(middle: Text('Liked', style: TextStyle(fontSize: 20))),
    content: CachedTab(
      controller: pctrl,
      cache: pctrl.stateFor(getKey(id: _uid, screen: Screen.favorite)),
      message: "There's no liked yet.",
      onInit: () => pctrl.loadUserFavorites(_uid),
      onMore: () => pctrl.loadUserFavorites(_uid),
      onRefresh: () => pctrl.loadUserFavorites(_uid, size: 100),
      builder: (item) => FeedRefernece(item),
    ),
  );
}
