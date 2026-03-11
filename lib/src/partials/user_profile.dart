import 'package:flutter/material.dart';
import 'package:semesta/app/models/author.dart';
import 'package:semesta/public/extensions/context_extension.dart';
import 'package:semesta/public/helpers/feed_view.dart';
import 'package:semesta/public/helpers/params_helper.dart';
import 'package:semesta/src/components/layout/tab_sliver.dart';
import 'package:semesta/src/components/layout/bar_sliver.dart';
import 'package:semesta/src/components/layout/nested_scrollable.dart';
import 'package:semesta/src/components/layout/_tab.dart';
import 'package:semesta/src/components/user/profile_header.dart';
import 'package:semesta/src/components/user/profile_info.dart';

class UserProfile extends StatelessWidget {
  final bool authed;
  final Author _user;
  final int initIndex;
  final List<Widget> children;
  final ValueChanged<int>? onTap;
  final int postCount, mediaCount;
  const UserProfile(
    this._user, {
    super.key,
    this.children = const [],
    this.onTap,
    this.authed = false,
    this.initIndex = 0,
    this.postCount = 0,
    this.mediaCount = 0,
  });

  CountState get _count => switch (initIndex) {
    2 => CountState.render(mediaCount, FeedKind.media),
    _ => CountState.render(postCount),
  };

  @override
  Widget build(BuildContext context) => TabLayout(
    onTap: onTap,
    index: initIndex,
    tabs: ['Posts', 'Replies', 'Media'],
    builder: (ctrl, tab) => NestedScrollable(
      builder: (visible, _) => [
        TopBarSliver(
          pinned: visible,
          middle: Text(authed ? 'Your profile' : _user.name),
          end: IconButton(
            icon: Icon(authed ? Icons.settings : Icons.search),
            color: context.outline,
            onPressed: () {},
          ),
        ),

        ProfileHeader(_user, authed: authed),

        // Profile info section
        SliverToBoxAdapter(child: ProfileInfo(_count, _user)),

        // Tab bar section
        TabSliver(tab),
      ],
      child: TabBarView(controller: ctrl, children: children),
    ),
  );
}
