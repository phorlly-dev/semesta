import 'package:semesta/app/models/feed.dart';
import 'package:semesta/app/models/hashtag.dart';
import 'package:semesta/public/extensions/array_extension.dart';
import 'package:semesta/public/extensions/model_extension.dart';
import 'package:semesta/public/functions/func_helper.dart';
import 'package:semesta/public/helpers/audit_view.dart';
import 'package:semesta/public/helpers/class_helper.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/public/mixins/controller_mixin.dart';
import 'package:semesta/public/mixins/post_mixin.dart';
import 'package:semesta/app/controllers/controller.dart';
import 'package:semesta/public/helpers/feed_view.dart';
import 'package:semesta/public/utils/type_def.dart';

abstract class IFeedController extends IController<FeedView>
    with FeedControllerMixin {
  Waits<FeedView> loadMoreForYou({int size = 20, Object? newest}) async {
    final actions = await prepo.getAllActions(newest: newest);
    final [posts, reolies, reposts] = await waiting([
      prepo.getAll(size: size, newest: newest),
      prepo.subindex(size: size, newest: newest),
      getSubcombined(actions, size: size, newest: newest),
    ]);

    return [
      ...posts.fromFeeds(),
      ...reolies.fromFeeds(),
      ...reposts.fromActions(actions: actions, type: FeedKind.repost),
    ].map((element) {
      final feed = element.feed;
      uctrl.preloadFollow(feed.uid);
      actrl.preloadReaction(feed);
      return element;
    }).toList();
  }

  Waits<FeedView> loadMoreFollowing([int size = 20]) async {
    final actions = await urepo.getFollows(currentUid);
    if (actions.isEmpty) return nilA<FeedView>();

    final keys = actions.toKeys((value) => value.tid);
    final ractions = await prepo.getActions(keys, type: ActionType.repost);

    final [main, sub] = await waiting([
      getCombined(actions, size: size),
      getSubcombined(ractions, size: size),
    ]);

    return [
      ...main,
      ...sub,
    ].fromActions(actions: ractions, type: FeedKind.following);
  }

  Waits<FeedView> loadUserPosts(String uid, {int size = 20}) {
    return prepo
        .getPosts(uid, size: size)
        .then((value) => value.fromFeeds(uid));
  }

  Waits<FeedView> loadUserReposts(String uid, {int size = 20}) async {
    final actions = await prepo.getActions(uid, type: ActionType.repost);
    if (actions.isEmpty) return nilA<FeedView>();

    final merged = await getSubcombined(actions, size: size);
    return merged.fromActions(
      uid: uid,
      actions: actions,
      type: FeedKind.repost,
    );
  }

  Waits<FeedView> loadUserComments(String uid, {int size = 20}) {
    return prepo.getComments(uid, size: size).then((value) {
      return value.where((v) => v.pid.isNotEmpty).toList().fromFeeds(uid);
    });
  }

  Waits<FeedView> loadPostComments(String pid, {int size = 20}) {
    return prepo.getReplies(pid, size: size).then((value) {
      return value.where((v) => v.pid.isNotEmpty).toList().fromFeeds();
    });
  }

  Waits<FeedView> loadUserMedia(String uid, {int size = 20}) {
    return getMerged(uid, size: size).then((value) {
      return value
          .where((f) => f.media.isNotEmpty)
          .toList()
          .fromActions(uid: uid, type: FeedKind.media);
    });
  }

  Waits<FeedView> loadReelsMedia({int size = 20}) async {
    final [main, sub] = await waiting([
      prepo.getAll(size: size),
      prepo.subindex(size: size),
    ]);

    return [
      ...main,
      ...sub,
    ].where((e) => e.media.isNotEmpty && e.media[0].mp4).toList().fromFeeds();
  }

  //Load Favorites
  Waits<FeedView> loadUserFavorites(String uid, {int size = 20}) async {
    final actions = await prepo.getActions(uid);
    if (actions.isEmpty) return nilA<FeedView>();

    final merged = await getSubcombined(actions, size: size);
    return merged.fromActions(uid: uid, actions: actions, type: FeedKind.like);
  }

  ///Load Bookmarks
  Waits<FeedView> loadUserBookmarks(String uid, {int size = 20}) async {
    final actions = await prepo.getActions(uid, type: ActionType.save);
    if (actions.isEmpty) return nilA<FeedView>();

    final merged = await getSubcombined(actions, size: size);
    return merged.fromActions(uid: uid, actions: actions, type: FeedKind.save);
  }

  ///Load Hashtags
  Waits<Hashtag> loadHashtags(String input) async {
    final cached = searches[input];
    if (cached != null && cached.isFresh) return cached.items;

    final results = await prepo.getHashtags(input);

    searches[input] = CachedSearch(results, now);
    return results;
  }

  ///Load User Repost
  Wait<RepostView?> loadRepost(ActionTarget target, [String? uid]) {
    return prepo.getRepost(target, uid ?? currentUid);
  }

  ///Load User Quote
  Wait<WriterView?> loadWriter(Feed content, [bool primary = true]) {
    return prepo.getWriter(content, primary);
  }

  ///Load Post
  Wait<Feed?> loadFeed(String pid) => prepo.show(pid);
}
