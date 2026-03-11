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
