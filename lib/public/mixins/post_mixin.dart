import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rxdart/streams.dart';
import 'package:semesta/app/models/hashtag.dart';
import 'package:semesta/app/models/status.dart';
import 'package:semesta/app/repositories/search_repository.dart';
import 'package:semesta/public/extensions/model_extension.dart';
import 'package:semesta/public/functions/func_helper.dart';
import 'package:semesta/public/helpers/audit_view.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/app/models/reaction.dart';
import 'package:semesta/app/models/feed.dart';
import 'package:semesta/app/repositories/repository.dart';
import 'package:semesta/public/helpers/class_helper.dart';
import 'package:semesta/public/utils/type_def.dart';

enum ActionType { like, save, repost }

mixin PostMixin on IRepository<Feed> {
  Sync<ReactionView> reactionState$(ActionTarget target, String uid) {
    if (uid.isEmpty) return Stream.empty();

    return SyncLatest.combine3(
      has$(target.toPath(uid, ccol: favorites)),
      has$(target.toPath(uid, ccol: reposts)),
      has$(target.toPath(uid, ccol: bookmarks)),
      (like, repost, save) {
        return ReactionView(iLike: like, iRepost: repost, iSave: save);
      },
    ).shareReplay(maxSize: 1);
  }

  Waits<Reaction> getActions(
    dynamic value, {
    int size = 30,
    ActionType type = ActionType.like,
  }) => getReactions(size: size, col: colFor(type), {targetId: value});

  Waits<Feed> getComments(dynamic value, {int size = 20}) {
    return getInGrouped(size: size, {userId: value});
  }

  Waits<Feed> getReplies(String pid, {int size = 200}) {
    return getInGrouped(size: size, {postId: pid});
  }

  Waits<Feed> getPosts(dynamic value, {int size = 20, String key = userId}) {
    return prepo.query(size: size, {key: value, ...types});
  }

  Waits<Feed> getAll({int size = 20, Object? newest}) {
    return prepo.query(size: size, newest: newest, {
      ...types,
      visibility: public,
    });
  }

  Waits<Reaction> getAllActions({
    int size = 30,
    bool des = true,
    Object? newest,
    String col = reposts,
    String orderKey = made,
  }) => state(
    des: des,
    newest: newest,
    orderKey: orderKey,
    subcollection(col).limit(size),
  ).get().then((res) => getMore(res, Reaction.fromState));

  Waits<Hashtag> getHashtags(
    String input, {
    int size = 10,
    String key = 'last_used_at',
  }) async {
    Query<AsMap> res = collection(hashtags).limit(size);
    res = input.isEmpty ? state(res, orderKey: key) : findBy(res, input);

    return getMore(await res.get(), Hashtag.fromState);
  }

  Wait<RepostView?> getRepost(ActionTarget target, String uid) async {
    final res = await document(target.toPath(uid, ccol: reposts)).get();
    final data = await urepo.show(res.data()?[targetId]);
    final logged = pctrl.currentedUser(data?.id ?? uid);
    return data != null ? RepostView(data.id, data.name, logged) : null;
  }

  Wait<WriterView?> getWriter(Feed post, [bool primary = true]) async {
    final parent = await view(
      post.id,
      key: keyId,
      other: primary ? '' : post.pid,
    );
    if (parent == null) return null;

    final actor = await urepo.show(parent.uid);
    return actor != null ? WriterView(feed: parent, author: actor) : null;
  }

  SearchRepository<Feed> search() {
    return SearchRepository(searcher(), Feed.fromState);
  }
}
