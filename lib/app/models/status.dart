import 'package:flutter/material.dart';
import 'package:semesta/public/extensions/context_extension.dart';
import 'package:semesta/public/extensions/json_extension.dart';
import 'package:semesta/public/utils/type_def.dart';

enum FollowType { follow, followBack, following }

class FollowState {
  final FollowType type;
  final String label;
  final Color background, foreground;
  const FollowState._(this.type, this.label, this.background, this.foreground);

  factory FollowState.render(BuildContext context, FollowType type) {
    return switch (type) {
      FollowType.follow => FollowState._(
        FollowType.follow,
        'Follow',
        context.onSurface,
        context.scaffold,
      ),
      FollowType.followBack => FollowState._(
        FollowType.follow,
        'Follow back',
        context.onSurface,
        context.scaffold,
      ),
      FollowType.following => FollowState._(
        FollowType.follow,
        'Following',
        Colors.transparent,
        context.primary,
      ),
    };
  }
}

class FollowView {
  final bool iFollow;
  final bool uFollow;
  const FollowView({this.iFollow = false, this.uFollow = false});

  FollowType get action {
    if ((iFollow && !uFollow) || (iFollow && uFollow)) {
      return FollowType.following;
    }

    if (!iFollow && uFollow) return FollowType.followBack;

    return FollowType.follow;
  }

  String get banner {
    if (iFollow && !uFollow) return 'Following';
    if (!iFollow && uFollow) return 'Follows you';
    if (iFollow && uFollow) return 'You follow each other';

    return '';
  }
}

class Follow {
  final int iFollow;
  final int uFollow;
  const Follow({this.iFollow = 0, this.uFollow = 0});

  factory Follow.fromState(AsMap map) {
    return Follow(iFollow: map.asInt('i'), uFollow: map.asInt('u'));
  }

  Follow copyWith({int? iFollow, int? uFollow}) => Follow(
    iFollow: iFollow ?? this.iFollow,
    uFollow: uFollow ?? this.uFollow,
  );

  AsMap toPayload() => {'i': iFollow, 'u': uFollow};
}

class ReactionView {
  final bool iRepost;
  final bool iLike;
  final bool iSave;
  const ReactionView({
    this.iRepost = false,
    this.iLike = false,
    this.iSave = false,
  });
}
