import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/public/mixins/post_mixin.dart';
import 'package:semesta/public/utils/type_def.dart';
import 'package:semesta/app/models/feed.dart';
import 'package:semesta/app/repositories/repository.dart';
import 'package:semesta/public/helpers/class_helper.dart';

class PostRepository extends IRepository<Feed> with PostMixin {
  AsWait insert(Feed model) async {
    assert(model.uid.isNotEmpty);

    final id = model.pid;
    switch (model.type) {
      // ─────────────────────────────────────────────
      // ORIGINAL POST
      // ─────────────────────────────────────────────
      case Create.post:
        final newRef = reference();
        final payload = model.copyWith(id: newRef.id).toPayload();
        await newRef.set(payload);
        break;

      // ─────────────────────────────────────────────
      // QUOTE (standalone post with reference)
      // ─────────────────────────────────────────────
      case Create.quote:
        assert(id.isNotEmpty);

        final newRef = reference();
        final payload = model.copyWith(id: newRef.id).toPayload();
        await newRef.set(payload);
        break;

      // ─────────────────────────────────────────────
      // COMMENT
      // ─────────────────────────────────────────────
      case Create.reply:
        assert(id.isNotEmpty);

        final newRef = reference(id).collection(comments).doc();
        final payload = model.copyWith(id: newRef.id).toPayload();
        await newRef.set(payload);
        break;
    }
  }

  AsWait toggleReaction(
    String currentUid,
    ActionTarget target, [
    ActionType type = ActionType.like,
  ]) => switch (target) {
    ParentTarget(:final pid) => toggle(pid, currentUid, type),
    ChildTarget(:final pid, :final cid) => subtoggle(
      pid,
      cid,
      currentUid,
      type: type,
    ),
  };

  AsWait destroyPost(Feed post, [String col = comments]) {
    final id = post.id;
    final pid = post.pid;
    final docRef = reference(id).delete();

    clearCached(id);
    return switch (post.type) {
      Create.post => docRef,
      Create.quote => docRef,
      Create.reply => reference(pid).collection(col).doc(id).delete(),
    };
  }

  AsWait modifyPost(Feed post, [String col = comments]) {
    final id = post.id;
    final pid = post.pid;
    final docRef = reference(id).update(post.toPayload());

    clearCached(id);
    return switch (post.type) {
      Create.post => docRef,
      Create.quote => docRef,
      Create.reply => reference(
        pid,
      ).collection(col).doc(id).update(post.toPayload()),
    };
  }

  @override
  String get colName => posts;

  @override
  Feed fromState(AsMap map) => Feed.fromState(map);

  @override
  AsMap toPayload(Feed model) => model.toPayload();
}
