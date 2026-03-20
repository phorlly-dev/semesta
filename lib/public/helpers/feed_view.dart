import 'dart:async';
import 'package:semesta/app/models/feed.dart';
import 'package:semesta/app/models/reaction.dart';
import 'package:semesta/public/extensions/model_extension.dart';
import 'package:semesta/public/helpers/class_helper.dart';

enum FeedKind {
  like,
  post,
  repost,
  quote,
  reply,
  save,
  media,
  view,
  share,
  following,
  follower,
}

class FeedView implements HasAttributes {
  final String uid;
  final String rid; // unique per row

  final Feed feed;
  final Reaction? action;
  final FeedKind kind;

  FeedView(
    this.feed, {
    this.uid = '',
    this.rid = '',
    this.action,
    this.kind = FeedKind.post,
  }) : assert(feed.id.isNotEmpty, 'Feed View created with empty ${feed.id}');

  @override
  DateTime? get created => action?.createdAt ?? feed.createdAt;

  @override
  String get currentId => rid;

  @override
  String get targetId => uid;

  FeedView copyWith({
    Feed? feed,
    String? uid,
    String? rid,
    FeedKind? kind,
    Reaction? action,
  }) => FeedView(
    feed ?? this.feed,
    uid: uid ?? this.uid,
    rid: rid ?? this.rid,
    kind: kind ?? this.kind,
    action: action ?? this.action,
  );

  factory FeedView.fromState(
    Feed state, {
    String? uid,
    Reaction? action,
    FeedKind kind = FeedKind.post,
  }) => FeedView(
    state,
    action: action,
    kind: action?.type ?? kind,
    uid: uid ?? action?.tid ?? state.uid,
    rid: state.toId(
      kind: action?.type ?? kind,
      puid: uid ?? action?.tid ?? state.uid,
    ),
  );
}

class Debouncer {
  final Duration delay;
  Debouncer([this.delay = const Duration(milliseconds: 360)]);

  Timer? _timer;
  int _counter = 0;
  void run(FutureOr<void> Function() action) {
    _timer?.cancel();
    final current = ++_counter;

    _timer = Timer(delay, () async {
      await action();

      if (current != _counter) return; // ignore outdated
    });
  }

  void dispose() {
    _timer?.cancel();
  }
}
