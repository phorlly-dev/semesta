import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:semesta/public/extensions/context_extension.dart';
import 'package:semesta/public/extensions/controller_extension.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/public/helpers/params_helper.dart';
import 'package:semesta/public/helpers/utils_helper.dart';
import 'package:semesta/src/components/layout/_tab.dart';
import 'package:semesta/src/components/layout/bar_sliver.dart';
import 'package:semesta/src/components/layout/nested_scrollable.dart';
import 'package:semesta/src/components/layout/tab_sliver.dart';
import 'package:semesta/src/partials/following_tab.dart';
import 'package:semesta/src/partials/feeds_tab.dart';
import 'package:semesta/src/widgets/extra/animated_avatar.dart';
import 'package:semesta/src/widgets/extra/icon_menu.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => Obx(() {
    final user = pctrl.currentUser;

    return TabLayout(
      tabs: ['For you', 'Following'],
      builder: (ctrl, tab) {
        final kf = getKey(id: pctrl.currentUid, screen: Screen.following);
        final key = dctrl.index.value == 0 ? getKey() : kf;

        return NestedScrollable(
          builder: (value, _) => [
            TopBarSliver(
              lined: false,
              pinned: value,
              start: AnimatedAvatar(
                size: 32,
                MediaSource.network(user.media.url),
                onTap: () => Scaffold.of(context).openDrawer(),
              ),
              middle: GestureDetector(
                onTap: () => dctrl.letsgo(key),
                child: Text(
                  'Semesta',
                  style: context.tl?.copyWith(color: context.primary),
                ),
              ),
              end: IconMenu(
                color: context.outline,
                onClick: () => context.pushNamed(routes.suggest.name),
                icon: Icons.search,
                size: 26,
              ),
            ),

            TabSliver(tab, pinned: value),
          ],
          child: TabBarView(
            controller: ctrl,
            children: [FeedsTab(), FollowingTab()],
          ),
        );
      },
      onTap: (idx) async {
        dctrl.index.value = idx;

        if (idx == 1) {
          final meta = pctrl.metaFor('home:following');
          if (meta.dirty) {
            await pctrl.refreshFollowing();
            meta.dirty = false;
          }
        }
      },
    );
  });
}
