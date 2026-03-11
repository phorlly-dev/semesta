import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:semesta/public/extensions/context_extension.dart';
import 'package:semesta/public/extensions/model_extension.dart';
import 'package:semesta/public/helpers/audit_view.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/public/helpers/params_helper.dart';
import 'package:semesta/src/components/info/data_builder.dart';
import 'package:semesta/src/components/info/reposted_banner.dart';
import 'package:semesta/src/components/info/data_helper.dart';
import 'package:semesta/src/components/layout/sameple_header.dart';
import 'package:semesta/src/widgets/main/follow_button.dart';
import 'package:semesta/src/widgets/extra/animated_avatar.dart';
import 'package:semesta/src/widgets/extra/direction_x.dart';
import 'package:semesta/src/widgets/extra/direction_y.dart';
import 'package:semesta/src/widgets/extra/icon_menu.dart';

class HeaderSection extends StatelessWidget {
  final WriterView _cache;
  const HeaderSection(this._cache, {super.key});

  @override
  Widget build(BuildContext context) {
    final cache = _cache;
    final user = cache.author;
    final model = cache.feed;

    final uid = user.id;
    final uname = user.uname;
    final authed = pctrl.currentedUser(uid);

    return DirectionY(
      children: [
        RepostedBanner(model.toTarget),

        SamepleHeader(
          leading: AnimatedAvatar(
            MediaSource.network(user.media.url),
            padding: const EdgeInsets.only(top: 6.0),
            onTap: () => context.openProfile(uid, authed),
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
                          secondary: '$uname?',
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

            ReactionBuilder(
              model,
              (_, _, status) => IconMenu(
                onClick: () {
                  if (authed) {
                    context.openCurrent(
                      model,
                      profiled: false,
                      active: status.iSave,
                    );
                  } else {
                    context.openTarget(
                      model,
                      name: uname,
                      profiled: false,
                      active: status.iSave,
                    );
                  }
                },
              ),
            ),
          ],
          children: [
            DirectionX(
              crossAlignment: CrossAxisAlignment.center,
              children: [
                DisplayName(user.name),
                if (user.verified) ...[
                  SizedBox(width: 6),
                  Icon(Icons.verified, size: 14, color: context.primary),
                ],
              ],
            ),

            Username(uname),
          ],
        ),
      ],
    );
  }
}
