import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:semesta/app/models/hashtag.dart';
import 'package:semesta/public/extensions/model_extension.dart';
import 'package:semesta/public/functions/func_helper.dart';
import 'package:semesta/public/helpers/audit_view.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/public/mixins/repository_mixin.dart';
import 'package:semesta/app/models/reaction.dart';
import 'package:semesta/app/models/feed.dart';
import 'package:semesta/app/repositories/repository.dart';
import 'package:semesta/public/helpers/class_helper.dart';
import 'package:semesta/public/utils/type_def.dart';

enum ActionType { like, save, repost }

mixin PostMixin on IRepository<Feed> {
  ///Read Data from DB
  Sync<bool> reaction$(
    ActionTarget target,
    String uid, [
    ActionType type = ActionType.like,
  ]) => has$(target.toPath(uid, ccol: colFor(type)));

  Waits<Reaction> getActions(
    dynamic value, {
    int limit = 30,
    ActionType type = ActionType.like,
  }) => getReactions({targetId: value}, limit: limit, col: colFor(type));

  Waits<Feed> getComments(
    dynamic value, {
    int limit = 20,
    QueryMode mode = QueryMode.normal,
  }) => getInGrouped({userId: value}, limit: limit, mode: mode);

  Waits<Feed> getReplies(
    String pid, {
    int limit = 20,
    QueryMode mode = QueryMode.normal,
  }) => getInGrouped({postId: pid}, limit: limit, mode: mode);

  Waits<Feed> getPosts(
    dynamic value, {
    int limit = 20,
    String key = userId,
    QueryMode mode = QueryMode.normal,
  }) => prepo.query({key: value, ...types}, mode: mode, limit: limit);

  Waits<Feed> getAll({int limit = 20, QueryMode mode = QueryMode.normal}) {
    return prepo.query({...types, visibility: public}, mode: mode);
  }

  Waits<Reaction> getAllActions({
    int limit = 30,
    bool descending = true,
    String orderKey = made,
    String col = reposts,
  }) => subcollection(col)
      .limit(limit)
      .orderBy(orderKey, descending: descending)
      .get()
      .then((res) => getMore(res, Reaction.fromState));

  Waits<Hashtag> getHashtags(
    String value, {
    int limit = 10,
    String key = 'last_used_at',
  }) async {
    final text = value.toLowerCase();
    Query<AsMap> res = collection(hashtags).limit(limit);
    res = value.isEmpty
        ? res.orderBy(key, descending: true)
        : res.orderBy(docId).startAt([text]).endAt(['$text\uf8ff']);

    return getMore(await res.get(), Hashtag.fromState);
  }

  Wait<RepostView?> getRepost(ActionTarget target, String uid) async {
    final res = await document(target.toPath(uid, ccol: reposts)).get();
    final data = await urepo.show(res.data()?[targetId]);
    return data != null ? RepostView(data.id, data.name, data.id == uid) : null;
  }

  Wait<ReferenceView?> getReference(Feed post, [bool primary = true]) async {
    final parent = await view(
      post.id,
      other: primary ? '' : post.pid,
      key: keyId,
    );
    if (parent == null) return null;

    final actor = await urepo.show(parent.uid);
    return actor != null ? ReferenceView(parent, actor) : null;
  }
}
