import 'package:semesta/app/models/model.dart';
import 'package:semesta/public/extensions/json_extension.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/public/utils/type_def.dart';

class Hashtag extends IModel<Hashtag> {
  final int count;
  final double score;
  final bool banned;
  const Hashtag({
    super.id = '',
    super.name = '',
    this.count = 0,
    this.score = 0,
    this.banned = false,
    super.createdAt,
    super.lastUsedAt,
  });

  @override
  Hashtag copyWith({
    String? id,
    int? count,
    String? name,
    bool? banned,
    double? score,
    String? display,
    DateTime? createdAt,
    DateTime? lastUsedAt,
  }) => Hashtag(
    id: id ?? this.id,
    name: name ?? this.name,
    banned: banned ?? this.banned,
    count: count ?? this.count,
    score: score ?? this.score,
    lastUsedAt: lastUsedAt ?? now,
    createdAt: createdAt ?? this.createdAt,
  );

  factory Hashtag.fromState(AsMap json) => Hashtag(
    id: json.id,
    name: json.name,
    score: json.asDouble('score'),
    count: json.asInt('count'),
    banned: json.asBool('banned'),
    createdAt: json.created,
    lastUsedAt: json.lastUsed,
  );

  @override
  AsMap toPayload() => {
    'id': id.trim(),
    'name': name.trim(),
    'count': count,
    'banned': banned,
    'score': score,
    'created_at': createdAt ?? serverTime,
    'last_used_at': lastUsedAt ?? serverTime,
  };
}
