import 'package:flutter/material.dart';
import 'package:get/get_utils/get_utils.dart';
import 'package:go_router/go_router.dart';
import 'package:semesta/app/models/author.dart';
import 'package:semesta/public/extensions/context_extension.dart';
import 'package:semesta/public/functions/func_helper.dart';
import 'package:semesta/public/helpers/feed_view.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/public/helpers/params_helper.dart';
import 'package:semesta/src/components/info/data_helper.dart';
import 'package:semesta/src/widgets/extra/icon_menu.dart';
import 'package:semesta/src/widgets/main/option_button.dart';
import 'package:semesta/src/widgets/extra/animated_count.dart';
import 'package:semesta/src/widgets/main/animated.dart';
import 'package:semesta/src/widgets/extra/animated_avatar.dart';
import 'package:semesta/src/widgets/extra/line.dart';
import 'package:semesta/src/widgets/extra/d_x.dart';
import 'package:semesta/src/widgets/extra/d_y.dart';

class AppDrawer extends StatelessWidget {
  final Author _user;
  const AppDrawer(this._user, {super.key});

  @override
  Widget build(BuildContext context) => Drawer(
    backgroundColor: context.card,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.only(
        topRight: Radius.circular(16),
        bottomRight: Radius.circular(16),
      ),
    ),
    child: DY(
      children: [
        _UserInfo(_user),

        const Line(height: 24),

        // Menu
        _MenuItems(_user),

        // Bottom row
        _ThemeMode(),

        const SizedBox(height: 12),
      ],
    ),
  );
}

class _UserInfo extends StatelessWidget {
  final Author _user;
  const _UserInfo(this._user);

  @override
  Widget build(BuildContext context) => DY(
    margin: EdgeInsets.only(left: 24, right: 12, top: 16),
    children: [
      // Header
      DX(
        children: [
          AnimatedAvatar(
            MediaSource.network(_user.media.url),
            padding: EdgeInsets.only(top: 8),
            onTap: () {
              context.openProfile(_user.id, true);
              context.pop();
            },
          ),

          const Spacer(),
          IconButton(
            icon: const Icon(Icons.menu_open_rounded),
            onPressed: context.pop,
          ),
        ],
      ),

      Animated(
        child: DY(
          size: MainAxisSize.min,
          children: [DisplayName(_user.name), Username(_user.uname)],
        ),
        onTap: () {
          context.openProfile(_user.id, true);
          context.pop();
        },
      ),

      const SizedBox(height: 8),
      DX(
        spacing: 12,
        children: [_countState(context), _countState(context, false)],
      ),
    ],
  );

  Widget _countState(BuildContext context, [bool i = true]) {
    final index = i ? 1 : 0;
    final type = i ? FeedKind.following : FeedKind.follower;
    final value = i ? _user.follows.iFollow : _user.follows.uFollow;

    return AnimatedCount(
      value,
      kind: type,
      onTap: () {
        context.openFollow(
          routes.friendship,
          _user.id,
          idx: index,
          name: _user.name,
        );
        context.pop();
      },
    );
  }
}

class _MenuItems extends StatelessWidget {
  final Author _user;
  const _MenuItems(this._user);

  @override
  Widget build(BuildContext context) {
    final icon = 24.0;
    final uid = _user.id;
    final text = context.tm?.copyWith(fontWeight: context.fw7);

    return Expanded(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          OptionButton(
            'Profile',
            icon: Icons.person_outline,
            style: text,
            sizeIcon: icon,
            onTap: () => context.openProfile(uid, true),
          ),

          OptionButton(
            'Chat',
            style: text,
            sizeIcon: icon,
            icon: Icons.chat_outlined,
          ),
          OptionButton(
            'Saved',
            style: text,
            sizeIcon: icon,
            icon: Icons.bookmark_border,
            onTap: () => context.openById(routes.bookmark, uid),
          ),
          OptionButton(
            'Liked',
            style: text,
            sizeIcon: icon,
            icon: Icons.favorite_border,
            onTap: () => context.openById(routes.favorite, uid),
          ),

          const Line(),

          ExpansionTile(
            title: const Text(
              'Settings & Support',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            childrenPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 4,
            ),
            children: [
              _subitem('Settings'),
              _subitem('Help Center'),
              _subitem('About App'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _subitem(String title, {VoidCallback? onTap}) {
    return ListTile(title: Text(title), onTap: onTap);
  }
}

class _ThemeMode extends StatelessWidget {
  const _ThemeMode();

  @override
  Widget build(BuildContext context) => DX(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    mainAlignment: MainAxisAlignment.spaceBetween,
    children: [
      IconMenu(
        size: 24,
        color: context.onSurface,
        icon: context.isDarkMode ? Icons.light_mode : Icons.dark_mode,
        onClick: context.toggleTheme,
      ),
      IconMenu(
        size: 24,
        icon: Icons.logout,
        color: context.error,
        onClick: () async {
          await waiting([actrl.reset(), pctrl.reset(), uctrl.reset()]);
          await octrl.logout();
        },
      ),
    ],
  );
}
