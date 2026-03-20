import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rxdart/streams.dart';
import 'package:semesta/app/models/mention.dart';
import 'package:semesta/app/models/status.dart';
import 'package:semesta/app/repositories/search_repository.dart';
import 'package:semesta/public/functions/func_helper.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/app/models/reaction.dart';
import 'package:semesta/app/models/author.dart';
import 'package:semesta/app/repositories/repository.dart';
import 'package:semesta/public/utils/type_def.dart';

mixin UserMixin on IRepository<Author> {
  Sync<FollowView> followStatus$(String id, String uid) {
    if (id.isEmpty) return Stream.empty();

    return SyncLatest.combine2(
      has$('$users/$id/$following/$uid'),
      has$('$users/$uid/$following/$id'),
      (i, u) => FollowView(iFollow: i, uFollow: u),
    ).shareReplay(maxSize: 1);
  }

  Waits<Reaction> getFollows(String uid, {int size = 30, bool i = true}) => i
      ? getReactions({keyId: uid}, size: size, col: following)
      : getReactions({targetId: uid}, size: size);

  Waits<Mention> getMentions(
    String input,
    AsList values, {
    int size = 10,
    String key = keyId,
  }) async {
    Query<AsMap> res = collection(mentions).limit(size);
    res = input.isEmpty
        ? advancedState({key: values}, res, orderKey: docId)
        : findBy(res, input);

    return getMore(await res.get(), Mention.fromState);
  }

  Waits<Mention> findUsers(String input, [int size = 10]) async {
    if (input.isEmpty) return nilA<Mention>();

    final res = collection(mentions).limit(size);
    final [uname, name] = await waiting([
      findBy(res, input).get(),
      findBy(res, input, key: 'name').get(),
    ]);

    return getMerged2(uname, name, Mention.fromState);
  }

  SearchRepository<Author> search() {
    return SearchRepository(searcher("make_friendship"), Author.fromState);
  }
}
