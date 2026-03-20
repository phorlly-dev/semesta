import 'package:semesta/public/extensions/json_extension.dart';
import 'package:semesta/public/helpers/feed_view.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/public/helpers/params_helper.dart';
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

  int get refeed => quote + repost;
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

class StatsView {
  final String id;
  final int post;
  final int media;
  const StatsView({this.id = '', this.post = 0, this.media = 0});

  StatsView copyWith({String? id, int? post, int? media}) {
    return StatsView(
      id: id ?? this.id,
      post: post ?? this.post,
      media: media ?? this.media,
    );
  }

  CountState countStats([int index = 0]) => switch (index) {
    2 => CountState.render(media, FeedKind.media),
    _ => CountState.render(post),
  };
}
