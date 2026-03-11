import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:semesta/app/models/author.dart';
import 'package:semesta/public/extensions/context_extension.dart';
import 'package:semesta/public/helpers/feed_view.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/public/helpers/params_helper.dart';
import 'package:semesta/src/components/info/data_builder.dart';
import 'package:semesta/src/components/info/data_helper.dart';
import 'package:semesta/src/components/layout/sameple_header.dart';
import 'package:semesta/src/widgets/extra/animated_avatar.dart';
import 'package:semesta/src/widgets/extra/animated_count.dart';
import 'package:semesta/src/widgets/extra/break_section.dart';
import 'package:semesta/src/widgets/extra/direction_y.dart';
import 'package:semesta/src/widgets/main/animated.dart';
import 'package:semesta/src/widgets/main/follow_button.dart';

class UserSuggestionTile extends StatelessWidget {
  final Author _user;
  const UserSuggestionTile(this._user, {super.key});

  @override
  Widget build(BuildContext context) {
    final user = _user;
    final uid = user.id;
    final authed = pctrl.currentedUser(uid);

    return DirectionY(
      children: [
        Animated(
          child: SamepleHeader(
            spacing: 24,
            padding: EdgeInsets.symmetric(vertical: 6, horizontal: 16),
            leading: AnimatedAvatar(
              MediaSource.network(user.media.url),
              padding: EdgeInsets.only(top: 6),
            ),
            actions: [
              FollowBuilder(
                uid,
                (_, _, status) => FollowButton(
                  status.action,
                  onPressed: () {
                    if (status.iFollow) {
                      context.dialog(
                        icon: AnimatedAvatar(
                          size: 42,
                          MediaSource.network(user.media.url),
                        ),
                        children: [
                          CombinedText(
                            primary: 'Unfollow',
                            secondary: '@${user.uname}?',
                          ),
                        ],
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
              DisplayName(user.name),
              Username(user.uname),

              const SizedBox(height: 2.6),

              FollowBuilder(uid, (_, stats, _) {
                return AnimatedCount(stats.uFollow, kind: FeedKind.follower);
              }),
            ],
          ),
          onTap: () => context.openProfile(uid, authed),
        ),

        Padding(
          padding: const EdgeInsets.only(left: 66, bottom: 6, top: 4),
          child: const BreakSection(height: 2),
        ),
      ],
    );
  }
}
