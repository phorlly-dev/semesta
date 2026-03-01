import 'package:semesta/public/extensions/json_extension.dart';
import 'package:semesta/public/helpers/feed_view.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/public/utils/type_def.dart';

class Reaction {
  final bool removed;
  final FeedKind type;
  final String id, tid;
  final DateTime? createdAt;
  const Reaction({
    this.id = '',
    this.tid = '',
    this.removed = false,
    this.type = FeedKind.like,
    this.createdAt,
  });

  factory Reaction.fromState(AsMap map) => Reaction(
    removed: map.asBool('removed'),
    id: map.id,
    tid: map.asText('tid'),
    type: map.asEnum('type', FeedKind.values),
    createdAt: map.created,
  );

  AsMap toPayload() => {
    'id': id,
    'tid': tid,
    'removed': removed,
    'type': type.name,
    'created_at': serverTime,
  };

  Reaction copyWith({
    bool? removed,
    FeedKind? type,
    String? tid,
    String? id,
    DateTime? createdAt,
  }) => Reaction(
    type: type ?? this.type,
    removed: removed ?? this.removed,
    tid: tid ?? this.tid,
    createdAt: createdAt ?? this.createdAt,
    id: id ?? this.id,
  );
}
