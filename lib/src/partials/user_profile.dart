import 'package:flutter/material.dart';
import 'package:semesta/app/models/author.dart';
import 'package:semesta/src/components/layout/tab_sliver.dart';
import 'package:semesta/src/components/layout/bar_sliver.dart';
import 'package:semesta/src/components/layout/nested_scrollable.dart';
import 'package:semesta/src/components/layout/_tab.dart';
import 'package:semesta/src/components/user/profile_header.dart';
import 'package:semesta/src/components/user/profile_info.dart';
import 'package:semesta/src/widgets/extra/icon_menu.dart';

class UserProfile extends StatelessWidget {
  final bool authed;
  final Author _user;
  final List<Widget> children;
  final ValueChanged<int>? onTap;
  const UserProfile(
    this._user, {
    super.key,
    this.children = const [],
    this.onTap,
    this.authed = false,
  });

  @override
  Widget build(BuildContext context) => TabLayout(
    onTap: onTap,
    tabs: ['Posts', 'Replies', 'Media'],
    builder: (ctrl, tab) => NestedScrollable(
      builder: (visible, _) => [
        TopBarSliver(
          pinned: visible,
          middle: Text(authed ? 'Your profile' : _user.name),
          end: IconMenu(icon: authed ? Icons.settings : Icons.search),
        ),

        ProfileHeader(_user, authed: authed),

        // Profile info section
        SliverToBoxAdapter(child: ProfileInfo(_user)),

        // Tab bar section
        TabSliver(tab),
      ],
      child: TabBarView(controller: ctrl, children: children),
    ),
  );
}
