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
  String _uid = '';
  Cacher<FeedView> _state(String key) => pctrl.statesFor(key);

  @override
  void initState() {
    super.initState();
    _initUser();
  }

  Wait<Author?> _initUser() async {
    final uname = widget._uid.normalize();
    final user = await uctrl.loadUser(widget._uid, uname);
    if (user != null) {
      _uid = user.id;
      await pctrl.combineFeeds(_uid);
    }

    return user;
  }

  @override
  Widget build(BuildContext _) => Obx(() {
    final loading = pctrl.isLoading.value;
    final index = dctrl.current;

    return Overlapping(
      loading: loading,
      message: 'Processing',
      child: FutureBuilder(
        future: _initUser(),
        builder: (_, snapshot) {
          final wating = snapshot.connectionState == ConnectionState.waiting;
          if (!snapshot.hasData) {
            return PageLayout(
              header: !wating
                  ? TopBar(middle: Text("Not found for ${widget._uid}!"))
                  : null,
              content: const AnimatedCard(),
            );
          }

          final data = snapshot.data!;
          final uid = data.id;
          final authed = pctrl.currentedUser(uid);
          final kp = getKey(id: _uid, screen: Screen.post);
          final kc = getKey(id: _uid, screen: Screen.comment);

          return PageLayout(
            content: UserProfile(
              data,
              authed: authed,
              children: [
                UserPostsTab(uid),
                UserCommentsTab(uid),
                UserMediaTab(uid),
              ],
              onTap: (idx) {
                index.value = idx;

                switch (idx) {
                  case 1:
                    final meta = pctrl.metaFor(kc);
                    if (meta.dirty) {
                      pctrl.combineFeeds(uid).then((value) {
                        _state(kc).set(value);
                        meta.dirty = false;
                      });
                    }
                    break;

                  default:
                    final meta = pctrl.metaFor(kp);
                    if (meta.dirty) {
                      pctrl.combinePosts(uid).then((value) {
                        _state(kp).set(value);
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
