import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:semesta/app/services/firebase_service.dart';
import 'package:semesta/public/extensions/json_extension.dart';
import 'package:semesta/public/functions/func_helper.dart';
import 'package:semesta/public/functions/logger.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/public/utils/type_def.dart';
import 'package:semesta/app/models/reaction.dart';

enum QueryMode { normal, next, refresh }

typedef Runs<T> = AsWait Function(T run);

mixin RepositoryMixin<T> on FirebaseService {
  final docId = FieldPath.documentId;
  final Mapper<T> _cache = {};

  void clearCached(String id) {
    _cache.removeWhere((key, _) => key.contains(id));
  }

  /// Returns the Firestore collection colName
  String get colName;

  /// Convert model -> Firestore map
  AsMap toPayload(T model);

  /// Convert Firestore doc -> model
  T fromState(AsMap map);

  /// Get document by ID
  Wait<T?> show(String id) async {
    if (_cache.containsKey(id)) return _cache[id];

    final res = getOne(await reference(id).get(), fromState);
    _cache[id] = res;

    return res;
  }

  /// Get document by ID or USERNAME
  Wait<T?> view(String id, {String other = '', String key = 'uname'}) async {
    if (other.isEmpty) return show(id);

    return collection(colName)
        .limit(1)
        .orderBy(key, descending: true)
        .where(key, isEqualTo: other)
        .get()
        .then((value) => getOne(value.docs[0], fromState));
  }

  /// Get all documents (basic)
  Waits<T> index({
    int size = 20,
    bool des = true,
    Object? newest,
    String orderKey = made,
  }) async {
    final res = state(
      des: des,
      newest: newest,
      orderKey: orderKey,
      collection(colName).limit(size),
    );

    return getMore(await res.get(), fromState);
  }

  /// Get all documents (anvanced)
  Waits<T> subindex({
    int size = 20,
    bool des = true,
    Object? newest,
    String col = comments,
    String orderKey = made,
  }) async {
    final res = state(
      des: des,
      newest: newest,
      orderKey: orderKey,
      subcollection(col).limit(size),
    );

    return getMore(await res.get(), fromState);
  }

  /// Advanced query with multiple conditions
  Waits<T> query(
    AsMap conditions, {
    int size = 20,
    bool des = true,
    Object? newest,
    String orderKey = made,
  }) async {
    if (conditions.nil) return const [];

    Query<AsMap> res = advancedState(
      des: des,
      conditions,
      newest: newest,
      orderKey: orderKey,
      collection(colName).limit(size),
    );

    return getMore(await res.get(), fromState);
  }

  Sync<T> sync$(String doc) {
    if (doc.isEmpty) return Stream.empty();

    return handler(
      () => reference(doc).snapshots().map((res) {
        return getOne(res, fromState);
      }),
      message: 'Failed to stream data in: $doc',
    );
  }

  SyncDoc<AsMap> syncDoc$(String doc) {
    return document(doc).snapshots();
  }

  Sync<bool> has$(String doc) {
    return document(doc).snapshots().map((d) => d.exists);
  }

  CollectionReference<AsMap> collection(String col) => db.collection(col);
  Query<AsMap> subcollection(String col) {
    assert(col.isNotEmpty, 'Collection must not be empty');
    return db.collectionGroup(col);
  }

  DocumentReference<AsMap> document(String doc) {
    assert(!doc.contains('//'));
    return db.doc(doc);
  }

  DocumentReference<AsMap> reference([String? path]) {
    return collection(colName).doc(path);
  }

  AsWait submit(Runs<WriteBatch> start) => handler(() async {
    await start(db.batch());
  }, message: 'Failed to submit batch operation');

  AsWait execute(Runs<Transaction> start) {
    return db.runTransaction(start).onError((e, s) {
      HandleLogger.error('Transaction $T', error: e, stack: s);
      throw Exception('Transaction failed: ${e.toString()}');
    });
  }

  Query<AsMap> state(
    Query<AsMap> props, {
    bool des = true,
    Object? orderKey,
    Object? newest,
  }) {
    Query<AsMap> res = props;
    if (orderKey != null) res = res.orderBy(orderKey, descending: des);
    if (newest != null && orderKey != null) {
      res = res.where(orderKey, isGreaterThan: newest);
    }

    return res;
  }

  Query<AsMap> advancedState(
    AsMap conditions,
    Query<AsMap> props, {
    bool des = true,
    Object? orderKey,
    Object? newest,
  }) {
    Query<AsMap> res = state(
      props,
      des: des,
      newest: newest,
      orderKey: orderKey,
    );

    // Apply multiple where conditions
    conditions.forEach((key, value) {
      if (value is List) {
        res = res.where(key, whereIn: value);
      } else {
        res = res.where(key, isEqualTo: value);
      }
    });

    return res;
  }

  Wait<Object> callable(String name, [AsMap params = const {}]) async {
    final opt = HttpsCallableOptions(limitedUseAppCheckToken: true);
    final res = await fn.httpsCallable(name, options: opt).call<Object>(params);

    HandleLogger.info('The function $name, return data: ${res.data}');
    return res.data;
  }

  Waits<T> getInOrder(
    AsList values, {
    int size = 20,
    Object? newest,
    String orderKey = made,
  }) async {
    if (values.isEmpty) return const [];

    final res = state(
      newest: newest,
      orderKey: orderKey,
      collection(colName).where(docId, whereIn: values).limit(size),
    );

    return getSelected(values, await res.get(), fromState);
  }

  Waits<T> getInSuborder(
    AsList values, {
    int size = 20,
    String key = keyId,
    Object? newest,
    String orderKey = made,
    String col = comments,
  }) async {
    if (values.isEmpty) return const [];

    final res = state(
      newest: newest,
      orderKey: orderKey,
      subcollection(col).where(key, whereIn: values).limit(size),
    );

    return getSelected(values, await res.get(), fromState);
  }

  Waits<Reaction> getReactions(
    AsMap conditions, {
    int size = 30,
    bool des = true,
    Object? newest,
    String orderKey = made,
    String col = followers,
  }) async {
    // if (conditions.nil) return const [];

    Query<AsMap> res = advancedState(
      des: des,
      conditions,
      newest: newest,
      orderKey: orderKey,
      subcollection(col).limit(size),
    );

    return getMore(await res.get(), Reaction.fromState);
  }

  Waits<T> getInGrouped(
    AsMap conditions, {
    int size = 20,
    bool des = true,
    Object? newest,
    String col = comments,
    String orderKey = made,
  }) async {
    if (conditions.nil) return const [];

    Query<AsMap> res = advancedState(
      des: des,
      conditions,
      newest: newest,
      orderKey: orderKey,
      subcollection(col).limit(size),
    );

    return getMore(await res.get(), fromState);
  }
}
