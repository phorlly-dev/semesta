import 'package:semesta/public/extensions/json_extension.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/public/utils/type_def.dart';

class StatsCount {
  final int like;
  final int view;
  final int reply;
  final int repost;
  final int quote;
  final int save;
  final int share;
  const StatsCount({
    this.like = 0,
    this.view = 0,
    this.reply = 0,
    this.repost = 0,
    this.quote = 0,
    this.save = 0,
    this.share = 0,
  });

  factory StatsCount.fromState(AsMap map) => StatsCount(
    like: map.asInt('like'),
    view: map.asInt('view'),
    reply: map.asInt('reply'),
    repost: map.asInt('repost'),
    quote: map.asInt('quote'),
    save: map.asInt('save'),
    share: map.asInt('share'),
  );

  AsMap toPayload() => {
    'like': like,
    'view': view,
    'reply': reply,
    'repost': repost,
    'quote': quote,
    'save': save,
    'share': share,
  };

  StatsCount copyWith({
    int? like,
    int? view,
    int? reply,
    int? repost,
    int? quote,
    int? save,
    int? share,
  }) => StatsCount(
    like: like ?? this.like,
    quote: quote ?? this.quote,
    reply: reply ?? this.reply,
    repost: repost ?? this.repost,
    save: save ?? this.save,
    share: share ?? this.share,
    view: view ?? this.view,
  );
}

class DailyCount {
  final String id;
  final int count;
  final DateTime? createdAt;
  const DailyCount({this.id = '', this.count = 0, this.createdAt});

  factory DailyCount.fromState(AsMap json) => DailyCount(
    id: json.id,
    count: json.asInt('count'),
    createdAt: json.created,
  );

  DailyCount copyWith({String? id, int? count, DateTime? createdAt}) {
    return DailyCount(
      id: id ?? this.id,
      count: count ?? this.count,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  AsMap toPayload() => {
    'id': id,
    'count': count,
    'created_at': createdAt ?? serverTime,
  };
}

class Follow {
  final int i, u;
  const Follow({this.i = 0, this.u = 0});

  factory Follow.fromState(AsMap map) {
    return Follow(i: map.asInt('i'), u: map.asInt('u'));
  }

  Follow copyWith({int? i, int? u}) => Follow(i: i ?? this.i, u: u ?? this.u);

  AsMap toPayload() => {'i': i, 'u': u};
}
