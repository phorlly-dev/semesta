import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:rxdart/streams.dart';

typedef Wait<T> = Future<T>;
typedef Sync<T> = Stream<T>;
typedef Mapper<T> = Map<String, T>;
typedef Cacher<T> = RxList<T>;

typedef AsWait = Wait<void>;
typedef AsList = List<String>;
typedef Waits<T> = Wait<List<T>>;
typedef AsDef = AsWait Function();
typedef AsMap = Mapper<dynamic>;
typedef AsError = void Function(Object error, StackTrace stack);

typedef Doc<T> = DocumentSnapshot<T>;
typedef SyncDoc<T> = Sync<Doc<T>>;
typedef Ask<T> = QuerySnapshot<T>;
typedef AskDoc<T> = QueryDocumentSnapshot<T>;

typedef Callback<T> = T Function();
typedef Def<R> = Wait<R> Function();
typedef Defo<T, R> = R Function(T value);
typedef Defox<P, S, R> = R Function(P primary, S secondary);
typedef PgCtrl<T> = PagingController<int, T>;
typedef SyncLatest<T, R> = CombineLatestStream<T, R>;
