import 'package:semesta/app/models/model.dart';
import 'package:semesta/public/extensions/json_extension.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/public/utils/type_def.dart';

enum RecentType { text, user }

class RecentSearch extends IModel<RecentSearch> {
  final String url;
  final RecentType type;
  const RecentSearch({
    super.id,
    super.name,
    this.url = '',
    super.createdAt,
    this.type = RecentType.text,
  });

  @override
  RecentSearch copyWith({
    String? id,
    String? name,
    String? url,
    RecentType? type,
  }) => RecentSearch(
    id: id ?? this.id,
    url: url ?? this.url,
    name: name ?? this.name,
    type: type ?? this.type,
  );

  factory RecentSearch.fromState(AsMap map) => RecentSearch(
    id: map.id,
    name: map.name,
    url: map.asText('url'),
    createdAt: map.created,
    type: map.asEnum('type', RecentType.values),
  );

  @override
  AsMap toPayload() => {
    'id': id,
    'url': url,
    'name': name.trim(),
    'type': type.name,
    'created_at': now,
  };
}
