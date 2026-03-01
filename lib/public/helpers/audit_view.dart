import 'package:flutter/material.dart';
import 'package:semesta/app/models/author.dart';
import 'package:semesta/app/models/feed.dart';
import 'package:semesta/app/models/reaction.dart';
import 'package:semesta/app/models/stats.dart';
import 'package:semesta/public/helpers/class_helper.dart';

class AuthedView implements HasAttributes {
  final Author author;
  final Reaction action;
  const AuthedView(this.author, this.action);

  @override
  DateTime? get created => action.createdAt;

  @override
  String get currentId => action.id;

  @override
  String get targetId => action.tid;
}

class StatusView with ChangeNotifier {
  final Author author;
  final bool authed;
  bool iFollow;
  final bool uFollow;
  Follow get follows => author.follows;

  StatusView(
    this.author, {
    this.authed = false,
    this.iFollow = false,
    this.uFollow = false,
  });

  StatusView copyWith({
    Author? author,
    Author? actor,
    bool? authed,
    bool? iFollow,
    bool? uFollow,
  }) => StatusView(
    author ?? this.author,
    authed: authed ?? this.authed,
    iFollow: iFollow ?? this.iFollow,
    uFollow: uFollow ?? this.uFollow,
  );

  void toggle() {
    int v = follows.i;
    iFollow = !iFollow;
    author.copyWith(follows: follows.copyWith(i: iFollow ? v++ : v--));
    notifyListeners();
  }
}

class ActionsView with ChangeNotifier {
  final Feed feed;
  final ActionTarget target;

  bool reposted;
  bool favorited;
  bool bookmarked;

  int get view => stats.view;
  int get quote => stats.quote;
  int get share => stats.share;
  int get favorite => stats.like;
  int get bookmark => stats.save;
  int get repost => stats.repost;
  int get comment => stats.reply;
  String get pid => feed.id;

  ActionsView(
    this.feed,
    this.target, {
    this.reposted = false,
    this.favorited = false,
    this.bookmarked = false,
  });

  StatsCount get stats => feed.stats;

  void toggleBookmark() {
    int v = stats.save;
    bookmarked = !bookmarked;
    stats.copyWith(save: bookmarked ? v++ : v--);
    notifyListeners();
  }

  void toggleFavorite() {
    int v = stats.like;
    favorited = !favorited;
    stats.copyWith(like: favorited ? v++ : v--);
    notifyListeners();
  }

  void toggleRepost() {
    int v = stats.repost;
    reposted = !reposted;
    stats.copyWith(repost: reposted ? v++ : v--);
    notifyListeners();
  }
}

class RepostView {
  final bool authed;
  final String uid, name;
  const RepostView(this.uid, this.name, [this.authed = false]);
}

class ReferenceView {
  final Feed feed;
  final Author author;
  const ReferenceView(this.feed, this.author);
}
