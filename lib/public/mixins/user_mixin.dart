import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rxdart/streams.dart';
import 'package:semesta/app/models/mention.dart';
import 'package:semesta/app/models/status.dart';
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
    AsList keys, {
    int size = 10,
    String key = keyId,
  }) async {
    final text = input.toLowerCase();
    Query<AsMap> res = collection(mentions).limit(size);
    res = input.isEmpty
        ? res.orderBy(docId).where(key, whereIn: keys)
        : res.orderBy(docId).startAt([text]).endAt(['$text\uf8ff']);

    return getMore(await res.get(), Mention.fromState);
  }
}
