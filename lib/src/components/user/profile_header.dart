import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import 'package:semesta/app/models/author.dart';
import 'package:semesta/public/extensions/context_extension.dart';
import 'package:semesta/public/extensions/string_extension.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/public/helpers/params_helper.dart';
import 'package:semesta/src/components/layout/header_pinable.dart';
import 'package:semesta/src/components/layout/stacked_overlap.dart';
import 'package:semesta/src/widgets/main/custom_image.dart';
import 'package:semesta/src/widgets/extra/animated_avatar.dart';

class ProfileHeader extends StatelessWidget {
  final Author _user;
  final bool authed;
  final double expanded;
  final double collapsed;
  final bool pinned, floating;
  const ProfileHeader(
    this._user, {
    super.key,
    this.authed = false,
    this.expanded = 160,
    this.collapsed = kToolbarHeight,
    this.pinned = false,
    this.floating = false,
  });

  @override
  Widget build(BuildContext context) => HeaderPinable(
    pinned: pinned,
    rebuildable: true,
    floating: floating,
    collapsed: collapsed,
    expanded: expanded,
    builder: (min, max, shrink) {
      final pt = context.mediaQuery.padding.top;
      final progress = (shrink / (max - min)).clamp(0.0, 1.0);

      // Avatar sizes (X-like)
      final amax = 72.0;
      final amin = 36.0;
      final asize = amax - (amax - amin) * progress;

      // Vertical movement
      final astartY = max - amax / 2 - 16;
      final avatarEndY = pt + (collapsed - amin) / 2;
      final avatarY = astartY - (astartY - avatarEndY) * progress;

      final media = _user.media;
      final cover = media.others;
      return StackedOverlap(
        clip: Clip.none,
        firstChild: CustomImage(
          cover.isNotEmpty
              ? MediaSource.network(cover[0])
              : MediaSource.asset('bg-cover.jpg'.toAsset()),
        ),
        children: [
          // Dark overlay (optional, X-like)
          Container(color: Colors.black.withValues(alpha: 0.15 * progress)),

          // Avatar
          Positioned(
            left: 16,
            top: avatarY,
            child: AnimatedAvatar(
              MediaSource.network(media.url),
              size: asize,
              onTap: () => context.openById(routes.avatar, _user.id),
            ),
          ),
        ],
      );
    },
  );
}
