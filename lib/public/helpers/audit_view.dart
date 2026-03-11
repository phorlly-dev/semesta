import 'package:semesta/app/models/author.dart';
import 'package:semesta/app/models/feed.dart';
import 'package:semesta/app/models/reaction.dart';
import 'package:semesta/app/models/stats.dart';
import 'package:semesta/app/models/status.dart';
import 'package:semesta/public/helpers/class_helper.dart';

class AuthedView implements HasAttributes {
  final Author author;
  final Reaction? action;
  const AuthedView(this.author, {this.action});

  @override
  DateTime? get created => action?.createdAt ?? author.createdAt;

  @override
  String get currentId => action?.id ?? author.id;

  @override
  String get targetId => action?.tid ?? author.id;
}

class RepostView {
  final bool authed;
  final String uid, name;
  const RepostView(this.uid, this.name, [this.authed = false]);
}

class WriterView {
  final Feed feed;
  final Author author;
  const WriterView({this.feed = const Feed(), this.author = const Author()});
}

class FollowYou {
  final Follow stats;
  final FollowView status;
  const FollowYou({
    this.stats = const Follow(),
    this.status = const FollowView(),
  });
}

class FeedStats {
  final StatsCount stats;
  final ReactionView status;
  const FeedStats({
    this.stats = const StatsCount(),
    this.status = const ReactionView(),
  });
}
