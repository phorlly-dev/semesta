import 'dart:async';
import 'package:semesta/public/extensions/array_extension.dart';
import 'package:semesta/public/functions/logger.dart';
import 'package:semesta/public/utils/type_def.dart';

/// Safely parses a single JSON object into type [T].
T? safeParse<T extends Object?>(dynamic data, Defo<AsMap, T> from) {
  if (data == null || data is! Map) return null;

  return handler<T>(
    () => from(AsMap.from(data)),
    type: MessageInfo.warning,
    message: 'Parsing to safeParse',
  );
}

T parseEnum<T extends Enum>(dynamic data, List<T> values) {
  if (data == null || data is! String || data.isEmpty) return values[0];

  return values.firstWhere((e) => e.name == data, orElse: () => values[0]);
}

/// Parses a map directly, assuming it's valid JSON.
/// Throws if invalid — use only for trusted sources.
T castToMap<T extends Object?>(dynamic data, Defo<AsMap, T> from) {
  if (data is! Map) {
    throw ArgumentError('Expected a Map but got ${data.runtimeType}');
  }

  return handler<T>(
    () => from(AsMap.from(data)),
    type: MessageInfo.warning,
    message: 'Parsing to castMap',
  );
}

/// Safely parses a list of JSON objects into a list of [T].
List<T> parseJsonList<T extends Object?>(dynamic data, Defo<AsMap, T> from) {
  if (data == null || data is! List) return nilA<T>();

  return handler<List<T>>(
    () => data.map<T>((e) => from(AsMap.from(e))).toList(),
    type: MessageInfo.warning,
    message: 'Parsing to JSON list',
  );
}

/// Parses to either a List
List<T> parseToList<T>(dynamic data) => handler<List<T>>(
  () => List<T>.from(data ?? nilA<T>()),
  type: MessageInfo.warning,
  message: 'Parsing to list',
);

/// Parses to either a Map
AsMap parseToMap(dynamic data) => handler<AsMap>(
  () => AsMap.from(data ?? nilJ<String>()),
  type: MessageInfo.warning,
  message: 'Parsing to map',
);

Mapper<T> getMap<T>(List<T> items, Defo<T, String> selector) => {
  for (var item in items) selector(item): item,
};

List<T> getSelected<T>(AsList values, Ask<AsMap> data, Defo<AsMap, T> from) {
  if (data.docs.isEmpty || values.isEmpty) return nilA<T>();

  return handler<List<T>>(() {
    final map = {for (var doc in data.docs) doc.id: from(doc.data())};
    return values.where(map.containsKey).map<T>((id) => map[id]!).toList();
  });
}

List<T> getMore<T>(Ask<AsMap> data, Defo<AsMap, T> from) {
  if (data.docs.isEmpty) return nilA<T>();

  return handler<List<T>>(
    () => data.docs.map<T>((e) => from(e.data())).toList(),
  );
}

List<T> getMerged2<T>(Ask<AsMap> data, Ask<AsMap> data2, Defo<AsMap, T> from) {
  return handler<List<T>>(() {
    final seen = <String>{};
    final results = <AskDoc<AsMap>>[];

    for (final doc in data.docs) {
      results.add(doc);
      seen.add(doc.id);
    }

    for (final doc in data2.docs) {
      if (!seen.contains(doc.id)) {
        results.add(doc);
      }
    }

    return results.map<T>((e) => from(e.data())).toList();
  });
}

Waits<T> waiting<T>(Iterable<Wait<T>> futures) => Future.wait(futures);
Wait<T> sleep<T>({
  Duration timer = const Duration(seconds: 1),
  Callback<T>? callback,
}) => Future.delayed(timer, callback);

PgCtrl<T> paging<T>(List<T> elements, [int size = 20]) => PgCtrl<T>(
  getNextPageKey: (state) {
    final items = state.flatItems;

    if (items.isEmpty) return 0;
    if (items.length >= elements.length) return null;

    return items.length;
  },
  fetchPage: (cursor) async {
    await sleep();
    final start = cursor;
    final end = (start + size).clamp(0, elements.length);

    return elements.sublist(start, end);
  },
);

T getOne<T>(Doc<AsMap> value, Defo<AsMap, T> from) {
  return from(value.data() ?? nilJ<T>());
}

List<T> nilA<T extends Object?>() => <T>[];
Mapper<T> nilJ<T extends Object?>() => <String, T>{};

enum MessageInfo { info, warning, error }

R handler<R extends Object?>(
  Callback<R> callback, {
  AsError? failure,
  String message = 'Something when wrong.',
  MessageInfo type = MessageInfo.error,
}) {
  try {
    return callback();
  } catch (error, stack) {
    failure?.call(error, stack);
    Exception(error);
    StateError(error.toString());

    switch (type) {
      case MessageInfo.info:
        HandleLogger.info(
          "ℹ️ Caught info in: $message",
          error: error,
          stack: stack,
        );
        break;

      case MessageInfo.warning:
        HandleLogger.warning(
          "⚠️ Caught warning in: $message",
          error: error,
          stack: stack,
        );
        break;

      default:
        HandleLogger.error(
          "❌ Caught error in: $message",
          error: error,
          stack: stack,
        );
    }

    rethrow;
  }
}
