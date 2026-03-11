import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:semesta/app/models/author.dart';
import 'package:semesta/public/extensions/controller_extension.dart';
import 'package:semesta/public/extensions/array_extension.dart';
import 'package:semesta/public/extensions/string_extension.dart';
import 'package:semesta/public/helpers/feed_view.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/public/helpers/utils_helper.dart';
import 'package:semesta/public/utils/type_def.dart';
import 'package:semesta/src/components/global/animated_card.dart';
import 'package:semesta/src/components/layout/_page.dart';
import 'package:semesta/src/components/layout/top_bar.dart';
import 'package:semesta/src/components/layout/overlapping.dart';
import 'package:semesta/src/partials/user_profile.dart';
import 'package:semesta/src/partials/user_comments_tab.dart';
import 'package:semesta/src/partials/user_media_tab.dart';
import 'package:semesta/src/partials/user_posts_tab.dart';

class ProfilePage extends StatefulWidget {
  final String _uid;
  final bool authed;
  const ProfilePage(this._uid, this.authed, {super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  int _idx = 0;
  String _uid = '';

  @override
  void initState() {
    super.initState();
    _initUser();
  }

  String get _kp => getKey(id: _uid, screen: Screen.post);
  String get _kc => getKey(id: _uid, screen: Screen.comment);
  String get _km => getKey(id: _uid, screen: Screen.media);
  Cacher<FeedView> _state(String key) => pctrl.stateFor(key);

  Wait<Author?> _initUser() async {
    final uname = widget._uid.normalize();
    final user = await uctrl.loadUser(widget._uid, uname);
    if (user != null) {
      _uid = user.id;
      uctrl.preloadFollow(_uid);
      pctrl
        ..combinePosts(_uid).then((value) => _state(_kp).set(value))
        ..combineFeeds(_uid).then((value) => _state(_kc).set(value));
    }

    return user;
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final loading = pctrl.isLoading.value;

      return Overlapping(
        loading: loading,
        message: 'Processing',
        child: FutureBuilder(
          future: _initUser(),
          builder: (_, snapshot) {
            if (!snapshot.hasData) {
              return PageLayout(
                header: TopBar(middle: Text("Not found for ${widget._uid}!")),
                content: const AnimatedCard(),
              );
            }

            final data = snapshot.data!;
            final id = data.id;
            final authed = pctrl.currentedUser(id);

            return PageLayout(
              content: UserProfile(
                data,
                initIndex: _idx,
                authed: authed,
                postCount: _state(_kc).length,
                mediaCount: _state(_km).length,
                children: [
                  UserPostsTab(id),
                  UserCommentsTab(id),
                  UserMediaTab(id),
                ],
                onTap: (idx) {
                  setState(() => _idx = idx);

                  switch (idx) {
                    case 1:
                      final meta = pctrl.metaFor(_kc);
                      if (meta.dirty) {
                        pctrl.combineFeeds(id).then((value) {
                          _state(_kc).set(value);
                          meta.dirty = false;
                        });
                      }
                      break;

                    default:
                      final meta = pctrl.metaFor(_kp);
                      if (meta.dirty) {
                        pctrl.combinePosts(id).then((value) {
                          _state(_kp).set(value);
                          meta.dirty = false;
                        });
                      }
                  }
                },
              ),
            );
          },
        ),
      );
    });
  }
}
