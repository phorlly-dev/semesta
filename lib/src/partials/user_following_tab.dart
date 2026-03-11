import 'package:flutter/material.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/src/components/user/follow_tile.dart';
import 'package:semesta/src/components/global/cached_tab.dart';

class UserFollowingTab extends StatelessWidget {
  final String _uid;
  const UserFollowingTab(this._uid, {super.key});

  @override
  Widget build(BuildContext _) => CachedTab(
    controller: uctrl,
    cache: uctrl.stateFor('follow:$_uid:following'),
    message: "There's no followings yet.",
    onInit: () => uctrl.loadUserFollowing(_uid),
    onMore: () => uctrl.loadUserFollowing(_uid),
    onRefresh: () => uctrl.loadUserFollowing(_uid, size: 100),
    builder: (item) => FollowTile(item.author),
  );
}
