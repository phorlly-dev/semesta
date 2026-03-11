import 'package:flutter/material.dart';
import 'package:semesta/public/helpers/params_helper.dart';
import 'package:semesta/src/components/layout/header_pinable.dart';
import 'package:semesta/src/components/layout/stacked_overlap.dart';
import 'package:semesta/src/widgets/extra/avatar_editable.dart';
import 'package:semesta/src/widgets/extra/cover_editable.dart';

class ProfileHeaderEditable extends StatelessWidget {
  final double expanded;
  final MediaSource _avatar;
  final MediaSource _cover;
  final VoidCallback? onCover, onAvatar;
  const ProfileHeaderEditable(
    this._avatar,
    this._cover, {
    super.key,
    this.expanded = 160,
    this.onCover,
    this.onAvatar,
  });

  @override
  Widget build(BuildContext _) => HeaderPinable(
    rebuildable: true,
    collapsed: kToolbarHeight + 40,
    expanded: expanded,
    builder: (min, max, shrink) => StackedOverlap(
      clip: Clip.none,
      firstChild: CoverEditable(_cover, onTap: onCover),
      nextChild: Positioned(
        left: 16,
        bottom: -36,
        child: AvatarEditable(_avatar, onTap: onAvatar, radius: 36),
      ),
    ),
  );
}
