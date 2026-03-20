import 'package:algolia_helper_flutter/algolia_helper_flutter.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/public/utils/type_def.dart';

class TabMeta {
  bool dirty = false;
}

abstract class HasAttributes {
  String get currentId;
  String get targetId;
  DateTime? get created;
}

sealed class ActionTarget {
  const ActionTarget();
}

class ParentTarget extends ActionTarget {
  final String pid;
  const ParentTarget(this.pid);
}

class ChildTarget extends ActionTarget {
  final String pid;
  final String cid;
  const ChildTarget(this.pid, this.cid);
}

class ProfileMeta {
  final String location;
  final String website;
  final DateTime? birthdate;
  final DateTime? joined;
  const ProfileMeta(this.location, this.website, {this.birthdate, this.joined});
}

class LocationSuggestion {
  final String primary; // e.g. "Los Angeles"
  final String secondary; // e.g. "CA, United States"
  final String? placeId; // optional (Google / Mapbox)
  const LocationSuggestion(this.primary, this.secondary, {this.placeId});
}

class ParsedText {
  final AsList hashtags;
  final AsList mentions;
  const ParsedText(this.hashtags, this.mentions);
}

class CachedSearch<T> {
  final List<T> items;
  final DateTime time;
  const CachedSearch(this.items, this.time);

  bool get isFresh => now.difference(time).inMinutes < 3;
}

class HitsPage<T> {
  final int key;
  final int? nextKey;
  final List<T> items;
  const HitsPage(this.items, this.key, [this.nextKey]);

  factory HitsPage.fromResponse(
    SearchResponse res,
    T Function(AsMap json) fromState,
  ) {
    final data = res.hits.map<T>(fromState).toList();
    final last = res.page >= res.nbPages;
    final next = last ? null : res.page + 1;
    return HitsPage(data, res.page, next);
  }
}
