import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:semesta/app/models/search.dart';
import 'package:semesta/public/functions/func_helper.dart';
import 'package:semesta/public/utils/type_def.dart';

class SearchManager {
  final int _max;
  final String _key;
  final Box<List> _box;
  SearchManager(this._box, {String key = 'recent', int max = 24})
    : _key = key,
      _max = max;

  final items = ValueNotifier<List<RecentSearch>>([]);

  List<RecentSearch> getRecents() {
    final respose = _box.get(_key, defaultValue: const []);
    return items.value = parseJsonList(respose, RecentSearch.fromState);
  }

  AsWait setRecent(RecentSearch item) async {
    final stored = getRecents();

    _clear(stored, item.name);
    stored.insert(0, item);

    if (stored.length > _max) stored.removeRange(_max, stored.length);
    await _set(stored);
  }

  AsWait removeRecent(String text) async {
    final stored = getRecents();

    _clear(stored, text);
    await _set(stored);
  }

  AsWait clearRecent() async {
    await _box.delete(_key);
    items.value = const [];
  }

  AsWait _set(List<RecentSearch> items) async {
    await _box.put(_key, items.map((e) => e.toPayload()).toList());
  }

  void _clear(List<RecentSearch> items, String text) {
    items.removeWhere((element) => element.name == text);
  }
}
