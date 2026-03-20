import 'package:flutter/material.dart';
import 'package:semesta/app/models/feed.dart';
import 'package:semesta/public/helpers/feed_view.dart';
import 'package:semesta/public/helpers/generic_helper.dart';

class VisibleToPost {
  final String label;
  final IconData icon;
  final Visible option;
  final VoidCallback? onTap;
  const VisibleToPost._(this.label, this.icon, this.option, this.onTap);

  factory VisibleToPost.public([ValueChanged<Visible>? onChanged]) {
    return VisibleToPost._(
      'Everyone',
      Icons.public,
      Visible.everyone,
      () => onChanged?.call(Visible.everyone),
    );
  }

  factory VisibleToPost.verified([ValueChanged<Visible>? onChanged]) {
    return VisibleToPost._(
      'Verified accounts',
      Icons.verified,
      Visible.verified,
      () => onChanged?.call(Visible.verified),
    );
  }

  factory VisibleToPost.following([ValueChanged<Visible>? onChanged]) {
    return VisibleToPost._(
      'Accounts you follow',
      Icons.people_alt_outlined,
      Visible.following,
      () => onChanged?.call(Visible.following),
    );
  }

  factory VisibleToPost.mentioned([ValueChanged<Visible>? onChanged]) {
    return VisibleToPost._(
      'Only accounts you mention',
      Icons.alternate_email_outlined,
      Visible.mentioned,
      () => onChanged?.call(Visible.mentioned),
    );
  }

  factory VisibleToPost.render(Visible visible) => switch (visible) {
    Visible.everyone => VisibleToPost.public(),
    Visible.verified => VisibleToPost.verified(),
    Visible.following => VisibleToPost.following(),
    Visible.mentioned => VisibleToPost.mentioned(),
  };
}

class CountState {
  final String key;
  final int value;
  final FeedKind kind;
  const CountState._(this.key, this.value, this.kind);

  factory CountState.render(int value, [FeedKind kind = FeedKind.post]) {
    final label = switch (kind) {
      FeedKind.like => favorites,
      FeedKind.post => posts,
      FeedKind.repost => reposts,
      FeedKind.quote => 'quotes',
      FeedKind.reply => comments,
      FeedKind.save => bookmarks,
      FeedKind.media => 'media',
      FeedKind.view => 'views',
      FeedKind.share => 'shares',
      FeedKind.following => following,
      FeedKind.follower => followers,
    };

    return CountState._(value == 1 ? kind.name : label, value, kind);
  }
}

class RouteNode {
  final String path;
  final String name;
  const RouteNode(this.path, this.name);

  RouteNode child(String subpath, String subname) {
    assert(!subpath.startsWith('/'), 'Child route must be relative: $subpath');

    return RouteNode('$path/$subpath', '$name.$subname');
  }
}

enum MediaSourceType { network, file, asset }

class MediaSource {
  final String path;
  final MediaSourceType type;
  const MediaSource._(this.type, this.path);

  factory MediaSource.network(String url) {
    return MediaSource._(MediaSourceType.network, url);
  }

  factory MediaSource.file(String filePath) {
    return MediaSource._(MediaSourceType.file, filePath);
  }

  factory MediaSource.asset(String assetPath) {
    return MediaSource._(MediaSourceType.asset, assetPath);
  }

  factory MediaSource.render(
    String path, [
    MediaSourceType type = MediaSourceType.network,
  ]) => switch (type) {
    MediaSourceType.network => MediaSource.network(path),
    MediaSourceType.file => MediaSource.file(path),
    MediaSourceType.asset => MediaSource.asset(path),
  };
}
