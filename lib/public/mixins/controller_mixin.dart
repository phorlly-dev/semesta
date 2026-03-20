import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:semesta/app/models/hashtag.dart';
import 'package:semesta/app/models/mention.dart';
import 'package:semesta/app/models/stats.dart';
import 'package:semesta/public/extensions/array_extension.dart';
import 'package:semesta/public/extensions/controller_extension.dart';
import 'package:semesta/public/extensions/model_extension.dart';
import 'package:semesta/app/models/reaction.dart';
import 'package:semesta/public/functions/func_helper.dart';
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

  final _states = nilJ<Cacher<FeedView>>();
  final searches = nilJ<CachedSearch<Hashtag>>();
  Cacher<FeedView> statesFor(String key) {
    return _states.putIfAbsent(key, () => Cacher());
  }

  final _meta = nilJ<TabMeta>();
  TabMeta metaFor(String key) => _meta.putIfAbsent(key, () => TabMeta());

  final _stats = nilJ<Rx<StatsView>>();
  Rx<StatsView> statsFor(String uid) {
    return _stats.putIfAbsent(uid, () => Rx(StatsView()));
  }

  //User cached
  String get currentUid => currentUser.id;
  bool currentedUser(String uid) {
    return currentUser.notNil && currentUid == uid;
  }

  Author get currentUser {
    final currentUser = uctrl.currentUser.value;
    if (currentUser.nil) return Author();

    return currentUser!;
  }

  final _seen = <String>{};
  void markViewed(ActionTarget target) {
    final key = target.toKey;
    if (_seen.contains(key)) return;

    _seen.add(key);

    sleep(callback: () => prepo.incrementView(target));
  }

  Waits<Feed> getSubcombined(
    List<Reaction> actions, {
    int size = 20,
    Object? newest,
  }) async {
    final keys = actions.toKeys((value) => value.id);
    final [main, sub] = await waiting([
      prepo.getInOrder(keys, size: size, newest: newest),
      prepo.getInSuborder(keys, size: size, newest: newest),
    ]);

    return [...main, ...sub];
  }

  Waits<Feed> getCombined(List<Reaction> actions, {int size = 20}) async {
    final keys = actions.toKeys((value) => value.tid);
    final [main, sub] = await waiting([
      prepo.getPosts(keys, size: size),
      prepo.getComments(keys, size: size),
    ]);

    return [...main, ...sub];
  }

  Waits<Feed> getMerged(String uid, {int size = 20}) async {
    final [main, sub] = await waiting([
      prepo.getPosts(uid, size: size),
      prepo.getComments(uid, size: size),
    ]);

    return [...main, ...sub];
  }

  @override
  AsWait reset() {
    _meta.clear();
    _seen.clear();
    _stats.clear();
    _states.clear();
    searches.clear();
    return super.reset();
  }
}

mixin ActionControllerMixin on IController<WriterView> {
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

  final _reacts = nilJ<Rxn<FeedStats>>();
  Rxn<FeedStats> reactsFor(Feed feed) {
    return _reacts.putIfAbsent(feed.toKey, () => Rxn(FeedStats()));
  }

  void preloadReaction(Feed feed) {
    final key = feed.toKey;
    if (subs.containsKey(key)) return;

    syncTrack<FeedStats>(
      key,
      actrl.favorite$(feed),
      (value) => reactsFor(feed).value = value,
    );
  }

  @override
  AsWait reset() {
    _reacts.clear();
    return super.reset();
  }
}

mixin UserControllerMixin on IController<AuthedView> {
  late Worker _authWorker;
  final currentUser = Rxn(Author());

  @override
  void onInit() {
    super.onInit();
    _authWorker = ever(octrl.currentUser, _onAuthChanged);
  }

  void _onAuthChanged(User? loggedIn) {
    if (loggedIn == null) {
      currentUser.value = null;
      return;
    }

    final uid = loggedIn.uid;
    if (subs.containsKey(uid)) return;
    syncTrack<Doc<AsMap>>(uid, urepo.syncDoc$('$users/$uid'), (value) {
      if (!value.exists) return;

      final data = Author.fromState(value.data()!, uid);
      currentUser.value = data;
    });
  }

  final _states = nilJ<Cacher<AuthedView>>();
  final searches = nilJ<CachedSearch<Mention>>();
  Cacher<AuthedView> statesFor(String key) {
    return _states.putIfAbsent(key, () => Cacher<AuthedView>());
  }

  final _follows = nilJ<Rxn<FollowYou>>();
  Rxn<FollowYou> followsFor(String uid) {
    return _follows.putIfAbsent(uid, () => Rxn(FollowYou()));
  }

  void preloadFollow(String uid) {
    if (subs.containsKey(uid)) return;

    syncTrack(
      uid,
      actrl.friendship$(uid),
      (value) => followsFor(uid).value = value,
    );
  }

  @override
  AsWait reset() {
    _states.clear();
    _follows.clear();
    searches.clear();
    _authWorker.dispose();
    return super.reset();
  }
}
