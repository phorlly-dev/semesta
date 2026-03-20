import 'dart:io';
import 'package:semesta/app/models/mention.dart';
import 'package:semesta/public/extensions/array_extension.dart';
import 'package:semesta/public/functions/func_helper.dart';
import 'package:semesta/public/helpers/class_helper.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/app/controllers/controller.dart';
import 'package:semesta/app/models/author.dart';
import 'package:semesta/public/helpers/audit_view.dart';
import 'package:semesta/public/mixins/controller_mixin.dart';
import 'package:semesta/public/utils/type_def.dart';

class UserController extends IController<AuthedView> with UserControllerMixin {
  String get loggedId => currentUser.value?.id ?? '';

  AsWait modifyProfile(Author model, [File? avatar, File? cover]) async {
    await handleAsync(() => urepo.updateUser(model, avatar, cover));
  }

  Wait<Author?> loadUser(String uid, [String uname = '']) {
    return urepo.view(uid, other: uname);
  }

  AsWait toggleFollow(String targetId) async {
    if (loggedId.isEmpty || targetId.isEmpty) return;

    await urepo.toggleFollow(loggedId, targetId);
  }

  Waits<AuthedView> loadUserFollowing(String uid, {int size = 20}) async {
    final actions = await urepo.getFollows(uid);
    if (actions.isEmpty) return nilA<AuthedView>();

    final keys = actions.toKeys((value) => value.tid);
    final users = await urepo.getInOrder(keys, size: size);
    return users.fromFollow(actions, (value) => value.tid).map((e) {
      preloadFollow(e.targetId);
      return e;
    }).toList();
  }

  Waits<AuthedView> loadUserFollowers(String uid, {int size = 20}) async {
    final actions = await urepo.getFollows(uid, i: false);
    if (actions.isEmpty) return nilA<AuthedView>();

    final keys = actions.toKeys((value) => value.id);
    final users = await urepo.getInOrder(keys, size: size);
    return users.fromFollow(actions, (value) => value.id).map((e) {
      preloadFollow(e.currentId);
      return e;
    }).toList();
  }

  Waits<AuthedView> loadSuggestions({int size = 20}) async {
    final res = await urepo.index(size: size);
    final actions = await urepo.getFollows(loggedId);
    final keys = actions.toKeys((value) => value.tid);

    return res.where((e) => e.id != loggedId && !keys.contains(e.id)).map((u) {
      preloadFollow(u.id);
      return AuthedView(u);
    }).toList();
  }

  Waits<Mention> loadMentions(String input) async {
    final actions = await urepo.getFollows(loggedId, size: 12);
    final cached = searches[input];

    if (actions.isEmpty) return nilA<Mention>();
    if (cached != null && cached.isFresh) return cached.items;

    final keys = actions.toKeys((value) => value.tid);
    final data = await urepo.getMentions(input, keys);
    final results = data.where((e) => e.id != loggedId).toList();

    searches[input] = CachedSearch(results, now);
    return results;
  }

  Waits<Mention> loadPeople(String input) async {
    final cached = searches[input];
    if (cached != null && cached.isFresh) return cached.items;

    final data = await urepo.findUsers(input);
    final results = data.where((e) => e.id != loggedId).toList();

    searches[input] = CachedSearch(results, now);
    return results;
  }
}
