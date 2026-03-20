import 'package:get/get.dart';
import 'package:rxdart/rxdart.dart';
import 'package:semesta/public/extensions/array_extension.dart';
import 'package:semesta/public/extensions/model_extension.dart';
import 'package:semesta/public/functions/custom_toast.dart';
import 'package:semesta/public/functions/func_helper.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/app/controllers/action_controller.dart';
import 'package:semesta/app/controllers/post_controller.dart';
import 'package:semesta/app/models/feed.dart';
import 'package:semesta/public/helpers/audit_view.dart';
import 'package:semesta/public/helpers/feed_view.dart';
import 'package:semesta/public/helpers/utils_helper.dart';
import 'package:semesta/public/utils/type_def.dart';

extension ActionControllerX on ActionController {
  Sync<FollowYou> friendship$(String uid) => SyncLatest.combine2(
    urepo.sync$(uid),
    urepo.followStatus$(currentUid, uid),
    (user, follow) => FollowYou(stats: user.follows, status: follow),
  ).shareReplay(maxSize: 1);

  Sync<FeedStats> favorite$(Feed feed) => SyncLatest.combine2(
    prepo.sync$(feed.toDoc),
    prepo.reactionState$(feed.toTarget, currentUid),
    (post, reaction) => FeedStats(stats: post.stats, status: reaction),
  ).shareReplay(maxSize: 1);
}

extension PostControllerX on PostController {
  Cacher<FeedView> _state(String key) => statesFor(key);

  /// A helper method to combine a user's posts and reposts into a single list of feed views, used for displaying a user's profile feed.
  Waits<FeedView> combinePosts(String uid, {int size = 20}) async {
    final [main, sub] = await waiting([
      loadUserPosts(uid, size: size),
      loadUserReposts(uid, size: size),
    ]);

    return [...main, ...sub];
  }

  /// A helper method to combine a user's posts, reposts,
  /// and comments into a single list of feed views, used for displaying a user's activity feed.
  Waits<FeedView> combineFeeds(String uid, {int size = 20}) async {
    final [main, sub] = await waiting([
      combinePosts(uid, size: size),
      loadUserComments(uid, size: size),
    ]);

    final items = [...main, ...sub];
    statsFor(uid).value = items.stats(uid);

    return items;
  }

  /// A helper method to refresh the user's posts and comments by clearing the current state
  /// and reloading the latest data, used for pull-to-refresh functionality on the profile and activity feeds.
  AsWait reloadPost() async {
    final pstate = _state(_getkey());
    pstate.clear();

    final cstate = _state(_getkey(Screen.comment));
    cstate.clear();

    await waiting([
      loadLatest(
        fetch: () => combinePosts(currentUid),
        apply: (items) => pstate.assignAll(items),
        onError: () => _showError('Failed to refresh'),
      ),
      loadLatest(
        fetch: () => combineFeeds(currentUid),
        apply: (items) => cstate.assignAll(items),
        onError: () => _showError('Failed to refresh'),
      ),
    ]);
  }

  /// A helper method to refresh the user's posts by clearing the current state
  /// and reloading the latest data, used for pull-to-refresh functionality on the profile feed.
  AsWait refreshPost() => loadLatest(
    fetch: () => loadMoreForYou(size: 100),
    apply: (items) => _state(getKey()).set(items.rankFeed(refreshSeed)),
    onError: () => _showError('Failed to refresh'),
  );

  /// A helper method to refresh the posts from followed users by clearing the current state
  /// and reloading the latest data, used for pull-to-refresh functionality on the home feed.
  AsWait refreshFollowing() => loadLatest(
    fetch: () => loadMoreFollowing(100),
    apply: (items) => _state(_getkey(Screen.following)).merge(items),
    onError: () => _showError('Failed to refresh'),
  );

  String _getkey([Screen screen = Screen.post]) {
    return getKey(id: currentUid, screen: screen);
  }

  void _showError(String title) {
    final message = error.value ?? 'Unknown error';
    CustomToast.error(message, title: title);
  }
}
