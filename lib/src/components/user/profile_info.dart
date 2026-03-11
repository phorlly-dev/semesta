import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:semesta/app/models/author.dart';
import 'package:semesta/public/extensions/context_extension.dart';
import 'package:semesta/public/extensions/date_time_extension.dart';
import 'package:semesta/public/helpers/class_helper.dart';
import 'package:semesta/public/helpers/feed_view.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/public/helpers/params_helper.dart';
import 'package:semesta/src/components/info/data_builder.dart';
import 'package:semesta/src/components/info/data_helper.dart';
import 'package:semesta/src/components/layout/stacked_overlap.dart';
import 'package:semesta/src/widgets/main/follow_button.dart';
import 'package:semesta/src/widgets/extra/animated_count.dart';
import 'package:semesta/src/widgets/extra/animated_button.dart';
import 'package:semesta/src/widgets/extra/direction_x.dart';
import 'package:semesta/src/widgets/extra/direction_y.dart';

class ProfileInfo extends StatelessWidget {
  final Author _user;
  final CountState _count;
  const ProfileInfo(this._count, this._user, {super.key});

  @override
  Widget build(BuildContext context) {
    final uid = _user.id;
    final authed = pctrl.currentedUser(uid);

    return StackedOverlap(
      clip: Clip.none,
      nextChild: _AuthorInfo(_user, _count),
      children: [
        Positioned(
          right: 8,
          child: authed
              ? AnimatedButton(
                  label: 'Edit Profile',
                  onPressed: () => context.openById(routes.edit, uid),
                )
              : FollowBuilder(
                  uid,
                  (context, _, status) => FollowButton(
                    status.action,
                    onPressed: () {
                      if (status.iFollow) {
                        context.dialog(
                          title: CombinedText(
                            primary: 'Unfollow',
                            secondary: '${_user.uname}?',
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
        ),
      ],
    );
  }
}

class _AuthorInfo extends StatelessWidget {
  final Author _user;
  final CountState _state;
  const _AuthorInfo(this._user, this._state);

  ProfileMeta get _meta => ProfileMeta(
    _user.location,
    _user.website,
    joined: _user.createdAt,
    birthdate: _user.birthdate,
  );

  @override
  Widget build(BuildContext _) => DirectionY(
    margin: const EdgeInsets.fromLTRB(16, 32, 12, 8),
    children: [
      DisplayName(_user.name, maxChars: 32),
      Username(_user.uname, maxChars: 36),
      const SizedBox(height: 12),

      if (_user.bio.isNotEmpty) ...[
        Bio(_user.bio, profiled: true),
        const SizedBox(height: 8),
      ],
      Wrap(spacing: 12, runSpacing: 6, children: _metaItems),

      const SizedBox(height: 12),
      DirectionX(spacing: 12, children: _countItems),
    ],
  );

  List<Widget> get _countItems => [
    _countState(),
    _countState(false),

    if (_state.value > 0) AnimatedCount(_state.value, kind: _state.kind),
  ];

  List<Widget> get _metaItems => [
    if (_meta.location.isNotEmpty)
      MetaItem(Icons.location_on_outlined, _meta.location, size: 18),

    if (_meta.website.isNotEmpty) MetaLink(_meta.website),

    if (_meta.birthdate != null)
      MetaItem(
        Icons.lightbulb_outlined,
        'Born ${_meta.birthdate!.toDate}',
        size: 18,
      ),

    if (_meta.joined != null)
      MetaItem(
        Icons.calendar_month_outlined,
        'Joined ${_meta.joined!.format('MMMM yyyy')}',
      ),

    if (_user.gender != Gender.other)
      MetaItem(Icons.group, toCapitalize(_user.gender.name)),
  ];

  Widget _countState([bool i = true]) {
    final uid = _user.id;
    return FollowBuilder(uid, (context, stats, _) {
      final index = i ? 1 : 0;
      final value = i ? stats.iFollow : stats.uFollow;
      final type = i ? FeedKind.following : FeedKind.follower;
      return AnimatedCount(
        value,
        kind: type,
        onTap: () async {
          await context.openFollow(
            routes.friendship,
            uid,
            name: _user.name,
            idx: index,
          );
        },
      );
    });
  }
}
