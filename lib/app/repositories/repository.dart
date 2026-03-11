import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:semesta/public/helpers/class_helper.dart';
import 'package:semesta/public/helpers/feed_view.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/public/mixins/post_mixin.dart';
import 'package:semesta/public/utils/type_def.dart';
import 'package:semesta/public/mixins/repository_mixin.dart';
import 'package:semesta/app/models/reaction.dart';
import 'package:semesta/app/repositories/generic_repository.dart';
import 'package:semesta/public/helpers/utils_helper.dart';

abstract class IRepository<T> extends GenericRepository
    with RepositoryMixin<T> {
  /// Add a new document
  Wait<String> store(T model) async {
    final ref = reference();
    final payload = toPayload((model as dynamic).copyWith(id: ref.id));
    await ref.set(payload);

    return ref.id;
  }

  /// Update an existing document
  AsWait update(String id, AsMap data) async {
    clearCached(id);
    await reference(id).update(data);
  }

  /// Delete a document
  AsWait destroy(String id) async {
    clearCached(id);
    await reference(id).delete();
  }

  AsWait incrementView(ActionTarget target, [String col = comments]) async {
    final ref = collection(colName);
    final view = toggleStats(FeedKind.view);

    return switch (target) {
      ParentTarget(:final pid) => await ref.doc(pid).update(view),
      ChildTarget(:final pid, :final cid) =>
        await ref.doc(pid).collection(col).doc(cid).update(view),
    };
  }

  /// [doc] - Source document ID (e.g., user ID)
  /// [subdoc] - Edge/target document ID (e.g., post ID)
  /// [type] - The reaction type key (default: ActionType.like)
  AsWait toggle(
    String doc,
    String subdoc, [
    ActionType type = ActionType.like,
  ]) async {
    final kind = kindFor(type);
    final sref = reference(doc);
    final ref = sref.collection(colFor(type)).doc(subdoc);
    final payload = Reaction(type: kind, id: doc, tid: subdoc).toPayload();

    await execute((run) async {
      if (!(await run.get(sref)).exists) return;

      if ((await run.get(ref)).exists) {
        run.delete(ref);
        run.update(sref, toggleStats(kind, -1));
      } else {
        run.set(ref, payload);
        run.update(sref, toggleStats(kind));
      }
    });
  }

  /// [mainDoc] - Source document ID (e.g., post ID)
  /// [doc] - Between/parent document ID (e.g., comment ID)
  /// [subdoc] - Edge/target document ID (e.g., user ID performing the action)
  /// [ type] - The reaction type key (default: ActionType.like)
  /// [col] - The subcollection name for reactions (default: 'comments')
  AsWait subtoggle(
    String mainDoc,
    String doc,
    String subdoc, {
    String col = comments,
    ActionType type = ActionType.like,
  }) async {
    final kind = kindFor(type);
    final sref = reference(mainDoc).collection(col).doc(doc);
    final ref = sref.collection(colFor(type)).doc(subdoc);
    final payload = Reaction(id: doc, tid: subdoc, type: kind).toPayload();

    await execute((run) async {
      if (!(await run.get(sref)).exists) return;

      if ((await run.get(ref)).exists) {
        run.delete(ref);
        run.update(sref, toggleStats(kind, -1));
      } else {
        run.set(ref, payload);
        run.update(sref, toggleStats(kind));
      }
    });
  }

  FieldValue setVal([int value = 1]) => FieldValue.increment(value);

  FeedKind kindFor(ActionType type) => switch (type) {
    ActionType.like => FeedKind.like,
    ActionType.save => FeedKind.save,
    ActionType.repost => FeedKind.repost,
  };

  String colFor(ActionType type) => switch (type) {
    ActionType.like => favorites,
    ActionType.save => bookmarks,
    ActionType.repost => reposts,
  };
}
