import 'package:flutter/material.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/public/helpers/utils_helper.dart';
import 'package:semesta/src/components/global/cached_tab.dart';
import 'package:semesta/src/components/global/feed_threaded.dart';

class FollowingTab extends StatelessWidget {
  const FollowingTab({super.key});

  @override
  Widget build(BuildContext _) {
    final data = pctrl.loadMoreFollowing;
    final kf = getKey(id: pctrl.currentUid, screen: Screen.following);
    return CachedTab(
      keyId: kf,
      controller: pctrl,
      cache: pctrl.statesFor(kf),
      message: "There's no posts in following yet.",
      onInit: data,
      onMore: data,
      onRefresh: () => data(100),
      builder: (item) => FeedThreaded(item),
    );
  }
}
