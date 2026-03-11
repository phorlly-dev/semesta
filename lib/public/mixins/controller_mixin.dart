import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:semesta/app/controllers/auth_controller.dart';
import 'package:semesta/public/extensions/array_extension.dart';
import 'package:semesta/public/extensions/controller_extension.dart';
import 'package:semesta/public/extensions/model_extension.dart';
import 'package:semesta/app/models/reaction.dart';
import 'package:semesta/public/helpers/audit_view.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/app/controllers/controller.dart';
import 'package:semesta/app/models/author.dart';
import 'package:semesta/app/models/feed.dart';
import 'package:semesta/public/helpers/feed_view.dart';
import 'package:semesta/public/helpers/class_helper.dart';
import 'package:semesta/public/helpers/utils_helper.dart';
import 'package:semesta/public/utils/type_def.dart';

mixin FeedControllerMixin on IController<FeedView> {
  // final ctrl = Get.find<UserController>();

  final Mapper<Cacher<FeedView>> _states = {};
  Cacher<FeedView> stateFor(String key) {
    return _states.putIfAbsent(key, () => Cacher());
  }

  final Mapper<TabMeta> _meta = {};
  TabMeta metaFor(String key) => _meta.putIfAbsent(key, () => TabMeta());

  //User cached
  String get currentUid => uctrl.currentUid.value;
  bool currentedUser(String uid) {
    return currentUser.id.isNotEmpty && currentUid == uid;
  }

  Author get currentUser {
    final currentUser = uctrl.currentUser.value;
    if (currentUser.nil) return Author();

    return uctrl.currentUser.value!;
  }

  final _seen = <String>{};
  void markViewed(ActionTarget target) {
    final key = target.toKey;
    if (_seen.contains(key)) return;

    _seen.add(key);

    Wait.delayed(const Duration(seconds: 1), () => prepo.incrementView(target));
  }

  Waits<Feed> getSubcombined(
    List<Reaction> actions, {
    int size = 20,
    Object? newest,
  }) async {
    final keys = actions.toKeys((value) => value.id);
    return [
      ...await prepo.getInOrder(keys, size: size, newest: newest),
      ...await prepo.getInSuborder(keys, size: size, newest: newest),
    ];
  }

  Waits<Feed> getCombined(List<Reaction> actions, {int size = 20}) async {
    final keys = actions.toKeys((value) => value.tid);
    return [
      ...await prepo.getPosts(keys, size: size),
      ...await prepo.getComments(keys, size: size),
    ];
  }

  Waits<Feed> getMerged(String uid, {int size = 20}) async {
    return [
      ...await prepo.getPosts(uid, size: size),
      ...await prepo.getComments(uid, size: size),
    ];
  }

  @override
  void onClose() {
    super.onClose();
    _meta.clear();
    _seen.clear();
    _states.clear();
  }
}

mixin ActionControllerMixin on GetxController {
  ///Playload
  // final _pctrl = Get.find<PostController>();
  // UserController get _uctrl => _pctrl.ctrl;

  bool currentedUser(String uid) => pctrl.currentedUser(uid);

  String get currentUid => pctrl.currentUid;
  String get kh => getKey();
  String get kp => getKey(id: currentUid, screen: Screen.post);
  String get kl => getKey(id: currentUid, screen: Screen.favorite);
  String get kb => getKey(id: currentUid, screen: Screen.bookmark);
  String get kc => getKey(id: currentUid, screen: Screen.comment);

  final Mapper<Rx<FeedStats>> _reactions = {};
  Rx<FeedStats> reacted(Feed feed) {
    return _reactions.putIfAbsent(feed.toKey, () => Rx(FeedStats()));
  }

  final Mapper<StreamSubscription<FeedStats>> _subreactions = {};
  void preloadReaction(Feed feed) {
    final key = feed.toKey;
    if (_subreactions.containsKey(key)) return;

    _subreactions[key] = actrl.favorite$(feed).listen((state) {
      reacted(feed).value = state;
    });
  }

  @override
  void onClose() {
    super.onClose();
    _reactions.clear();
    for (var element in _subreactions.values) {
      element.cancel();
    }
  }
}

mixin UserControllerMixin on IController<AuthedView> {
  final currentUid = ''.obs;
  final currentUser = Rxn<Author>();
  final _loggedUser = Get.find<AuthController>().currentUser;

  @override
  void onInit() {
    ever(_loggedUser, _onAuthChanged);
    super.onInit();
  }

  final Mapper<Cacher<AuthedView>> _states = {};
  Cacher<AuthedView> stateFor(String key) {
    return _states.putIfAbsent(key, () => Cacher<AuthedView>());
  }

  StreamSubscription<Doc<AsMap>>? _subuser;
  void _onAuthChanged(User? loggedIn) {
    if (loggedIn == null) {
      // Logged out → clear data
      _subuser?.cancel();
      currentUid.value = '';
      currentUser.value = null;
    } else {
      // Logged in → fetch new data
      final uid = loggedIn.uid;
      _subuser = urepo.syncDoc$('$users/$uid').listen((event) {
        if (!event.exists) return;

        final data = Author.fromState(event.data()!, uid);
        currentUid.value = data.id;
        currentUser.value = data;
      });
    }
  }

  final Mapper<Rx<FollowYou>> _follows = {};
  Rx<FollowYou> followed(String uid) {
    return _follows.putIfAbsent(uid, () => Rx(FollowYou()));
  }

  final Mapper<StreamSubscription<FollowYou>> _subfollows = {};
  void preloadFollow(String uid) {
    if (_subfollows.containsKey(uid)) return;

    _subfollows[uid] = actrl.friendship$(uid).listen((state) {
      followed(uid).value = state;
    });
  }

  @override
  void onClose() {
    super.onClose();
    _states.clear();
    _follows.clear();
    _subuser?.cancel();
    for (var element in _subfollows.values) {
      element.cancel();
    }
  }
}
