import 'package:flutter/material.dart';
import 'package:semesta/src/components/layout/tab_sliver.dart';
import 'package:semesta/src/components/layout/bar_sliver.dart';
import 'package:semesta/src/components/layout/nested_scrollable.dart';
import 'package:semesta/src/components/layout/_page.dart';
import 'package:semesta/src/components/layout/_tab.dart';
import 'package:semesta/src/partials/user_followers_tab.dart';
import 'package:semesta/src/partials/user_following_tab.dart';
import 'package:semesta/src/widgets/extra/icon_menu.dart';

class UserFollowPage extends StatelessWidget {
  final String _uid, _name;
  final int index;
  const UserFollowPage(this._uid, this._name, {super.key, this.index = 0});

  @override
  Widget build(BuildContext context) => PageLayout(
    content: TabLayout(
      index: index,
      tabs: ['Followers', 'Following'],
      builder: (ctrl, tab) => NestedScrollable(
        builder: (visible, _) => [
          TopBarSliver(
            lined: false,
            pinned: visible,
            middle: Text(_name),
            end: IconMenu(icon: Icons.person_add_alt_1_outlined),
          ),

          TabSliver(tab),
        ],
        child: TabBarView(
          controller: ctrl,
          children: [UserFollowersTab(_uid), UserFollowingTab(_uid)],
        ),
      ),
    ),
  );
}
