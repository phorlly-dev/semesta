import 'dart:io';
import 'package:semesta/app/models/media.dart';
import 'package:semesta/app/models/reaction.dart';
import 'package:semesta/app/services/storage_service.dart';
import 'package:semesta/public/helpers/feed_view.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/public/mixins/user_mixin.dart';
import 'package:semesta/public/utils/type_def.dart';
import 'package:semesta/app/models/author.dart';
import 'package:semesta/app/repositories/repository.dart';

class UserRepository extends IRepository<Author> with UserMixin {
  AsWait createUser(Author model) {
    return reference(model.id).set(model.toPayload());
  }

  AsWait updateUser(Author model, [File? avatarFile, File? coverFile]) async {
    final ki = model.id;
    final media = model.media;
    final ref = reference(ki);

    // Upload new files if provided
    final avatarMedia = await pushFile(ki, avatarFile, StoredIn.avatar);
    final coverMedia = await pushFile(ki, coverFile, StoredIn.cover);

    // Update user model with new file URLs
    clearCached(ki);
    final cached = Media(
      url: avatarMedia?.url ?? media.url,
      path: avatarMedia?.path ?? media.path,
      others: coverMedia != null
          ? [coverMedia.url, coverMedia.path]
          : media.others,
    );
    final updatedUser = model.copyWith(edited: true, media: cached);
    return ref.update(updatedUser.toPayload());
  }

  AsWait toggleFollow(String id, String uid) async {
    if (id == uid) return;

    final iref = reference(id);
    final uref = reference(uid);
    final iFollow = iref.collection(following).doc(uid);
    final uFollow = uref.collection(followers).doc(id);
    final data = Reaction(id: id, tid: uid, type: FeedKind.following);

    await execute((run) async {
      if (!(await run.get(iref)).exists) return;

      if ((await run.get(iFollow)).exists) {
        run.delete(iFollow);
        run.delete(uFollow);
        run.update(iref, {'follows.i': setVal(-1)});
        run.update(uref, {'follows.u': setVal(-1)});
      } else {
        run.set(iFollow, data.toPayload());
        run.set(uFollow, data.copyWith(type: FeedKind.follower).toPayload());
        run.update(iref, {'follows.i': setVal()});
        run.update(uref, {'follows.u': setVal()});
      }
    });
  }

  @override
  String get colName => users;

  @override
  Author fromState(AsMap map) => Author.fromState(map);

  @override
  AsMap toPayload(Author model) => model.toPayload();
}
