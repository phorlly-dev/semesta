import 'package:flutter/material.dart';
import 'package:semesta/public/helpers/audit_view.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/public/utils/type_def.dart';
import 'package:semesta/src/components/user/follow_tile.dart';
import 'package:semesta/src/components/global/cached_tab.dart';

class UserFollowingTab extends StatelessWidget {
  final String _uid;
  const UserFollowingTab(this._uid, {super.key});

  Waits<AuthedView> _data([int size = 20]) {
    return uctrl.loadUserFollowing(_uid, size: size);
  }

  @override
  Widget build(BuildContext _) => CachedTab(
    controller: uctrl,
    cache: uctrl.statesFor('follow:$_uid:following'),
    message: "There's no followings yet.",
    onInit: _data,
    onMore: _data,
    onRefresh: () => _data(100),
    builder: (item) => FollowTile(item.author),
  );
}
