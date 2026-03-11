import 'dart:io';
import 'package:semesta/app/models/mention.dart';
import 'package:semesta/public/extensions/array_extension.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/app/controllers/controller.dart';
import 'package:semesta/app/models/author.dart';
import 'package:semesta/public/helpers/audit_view.dart';
import 'package:semesta/public/mixins/controller_mixin.dart';
import 'package:semesta/public/utils/type_def.dart';

class UserController extends IController<AuthedView> with UserControllerMixin {
  AsWait modifyProfile(Author model, [File? avatar, File? cover]) async {
    await handleAsync(() => urepo.updateUser(model, avatar, cover));
  }

  Wait<Author?> loadUser(String uid, [String uname = '']) {
    return urepo.view(uid, other: uname);
  }

  AsWait toggleFollow(String targetId) async {
    final uid = currentUid.value;
    if (uid.isEmpty || targetId.isEmpty) return;

    await urepo.toggleFollow(uid, targetId);
  }

  Waits<AuthedView> loadUserFollowing(String uid, {int size = 20}) async {
    final actions = await urepo.getFollows(uid);
    if (actions.isEmpty) return const [];

    final keys = actions.toKeys((value) => value.tid);
    final users = await urepo.getInOrder(keys, size: size);
    return users.fromFollow(actions, (value) => value.tid).map((e) {
      preloadFollow(e.targetId);
      return e;
    }).toList();
  }

  Waits<AuthedView> loadUserFollowers(String uid, {int size = 20}) async {
    final actions = await urepo.getFollows(uid, i: false);
    if (actions.isEmpty) return const [];

    final keys = actions.toKeys((value) => value.id);
    final users = await urepo.getInOrder(keys, size: size);
    return users.fromFollow(actions, (value) => value.id).map((e) {
      preloadFollow(e.currentId);
      return e;
    }).toList();
  }

  Waits<AuthedView> loadSuggestions({int size = 20}) async {
    final uid = currentUid.value;
    final res = await urepo.index(size: size);
    final actions = await urepo.getFollows(uid);
    final keys = actions.toKeys((value) => value.tid);

    return res.where((e) => e.id != uid && !keys.contains(e.id)).map((u) {
      preloadFollow(u.id);
      return AuthedView(u);
    }).toList();
  }

  Waits<Mention> loadMentions(String input) async {
    final uid = currentUid.value;
    final actions = await urepo.getFollows(uid, size: 12);
    if (actions.isEmpty) return const [];

    final keys = actions.toKeys((value) => value.tid);
    final data = await urepo.getMentions(input, keys);
    return data.where((e) => e.id != uid).toList();
  }
}
