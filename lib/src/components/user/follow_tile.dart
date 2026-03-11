import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:semesta/app/models/author.dart';
import 'package:semesta/public/extensions/context_extension.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/public/helpers/params_helper.dart';
import 'package:semesta/src/components/info/data_builder.dart';
import 'package:semesta/src/components/info/data_helper.dart';
import 'package:semesta/src/components/layout/sameple_header.dart';
import 'package:semesta/src/widgets/extra/animated_avatar.dart';
import 'package:semesta/src/widgets/extra/break_section.dart';
import 'package:semesta/src/widgets/main/animated.dart';
import 'package:semesta/src/widgets/main/follow_button.dart';
import 'package:semesta/src/widgets/extra/direction_y.dart';

class FollowTile extends StatelessWidget {
  final Author _user;
  const FollowTile(this._user, {super.key});

  @override
  Widget build(BuildContext context) {
    final user = _user;
    final uid = user.id;
    final authed = actrl.currentedUser(uid);

    return Animated(
      child: DirectionY(
        children: [
          FollowBuilder(uid, (_, _, status) {
            if (status.uFollow) return const FollowBanner(start: 40);
            return const SizedBox.shrink();
          }),

          SamepleHeader(
            spacing: 24,
            padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 6, 8),
            leading: AnimatedAvatar(
              MediaSource.network(user.media.url),
              padding: const EdgeInsetsDirectional.only(top: 6),
            ),
            actions: [
              if (!authed)
                FollowBuilder(
                  uid,
                  (_, _, status) => FollowButton(
                    status.action,
                    onPressed: () {
                      if (status.iFollow) {
                        context.dialog(
                          title: CombinedText(
                            primary: 'Unfollow',
                            secondary: '${user.uname}?',
                          ),
                          children: [Text(unfollow)],
                          onConfirm: () {
                            context.pop();
                            actrl.toggleFollow(uid);
                          },
                          labelBtn: 'Unfollow',
                          iconBtn: Icons.person_remove_sharp,
                          color: context.onSurface,
                        );
                      } else {
                        actrl.toggleFollow(uid);
                      }
                    },
                  ),
                ),
            ],
            children: [
              DisplayName(user.name, maxChars: 32),
              Username(user.uname, maxChars: 50),
              if (user.bio.isNotEmpty) ...[SizedBox(height: 6), Bio(user.bio)],
            ],
          ),

          const BreakSection(bold: .4),
          const SizedBox(height: 8),
        ],
      ),
      onTap: () => context.openProfile(uid, authed),
    );
  }
}
