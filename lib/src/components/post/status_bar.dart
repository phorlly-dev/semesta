import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:semesta/public/extensions/context_extension.dart';
import 'package:semesta/public/extensions/string_extension.dart';
import 'package:semesta/public/helpers/audit_view.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/public/utils/connector.dart';
import 'package:semesta/public/helpers/params_helper.dart';
import 'package:semesta/src/components/global/text_expandable.dart';
import 'package:semesta/src/components/info/data_builder.dart';
import 'package:semesta/src/components/info/data_helper.dart';
import 'package:semesta/src/components/layout/sameple_header.dart';
import 'package:semesta/src/components/layout/stacked_overlap.dart';
import 'package:semesta/src/widgets/extra/animated_avatar.dart';
import 'package:semesta/src/widgets/extra/direction_x.dart';
import 'package:semesta/src/widgets/extra/icon_menu.dart';
import 'package:semesta/src/widgets/main/animated.dart';

class StatusBar extends StatelessWidget {
  final String? uid;
  final WriterView _cache;
  final Widget? child;
  final bool primary, profiled;
  final double start, end;
  const StatusBar(
    this._cache, {
    super.key,
    this.primary = true,
    this.child,
    this.profiled = false,
    this.start = 50,
    this.end = 360,
    this.uid,
  });

  @override
  Widget build(BuildContext context) {
    final center = (start * .5) + 1;
    final user = _cache.author;
    final model = _cache.feed;
    final authed = pctrl.currentedUser(user.id);

    return StackedOverlap(
      firstChild: primary
          ? Positioned.fill(
              child: CustomPaint(
                painter: Connector(
                  Offset(center, start),
                  Offset(center, end.h),
                  context.divider,
                ),
              ),
            )
          : const SizedBox.shrink(),
      nextChild: SamepleHeader(
        leading: AnimatedAvatar(
          MediaSource.network(user.media.url),
          padding: const EdgeInsets.only(top: 6),
          onTap: () async {
            if (profiled && !user.id.canNavigate(uid)) {
              return;
            }

            await context.openProfile(user.id, authed);
          },
        ),
        children: [
          Animated(
            child: DirectionX(
              crossAlignment: CrossAxisAlignment.center,
              children: [
                DisplayName(user.name),

                // const SizedBox(width: 6),
                // Username(user.uname),
                if (user.verified) ...[
                  const SizedBox(width: 4),
                  Icon(Icons.verified, size: 14, color: context.primary),
                ],

                const SizedBox(width: 6),
                Status(
                  icon: context.toIcon(model.visible),
                  created: model.createdAt,
                ),

                const Spacer(),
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
                          name: user.uname,
                          profiled: false,
                          active: status.iSave,
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
            onTap: () => context.openById(routes.detail, model.id),
          ),

          ?child,
          if (model.title.isNotEmpty) ...[
            TextExpandable(
              model.title,
              onLink: (value) async {
                if (value.startsWith('@')) {
                  await context.openProfile(value, false);
                } else {
                  print(value);
                }
              },
            ),

            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}
