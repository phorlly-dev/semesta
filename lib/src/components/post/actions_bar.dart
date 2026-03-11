import 'package:flutter/material.dart';
import 'package:semesta/app/models/feed.dart';
import 'package:semesta/public/extensions/context_extension.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/src/components/info/data_builder.dart';
import 'package:semesta/src/widgets/main/action_button.dart';
import 'package:semesta/src/widgets/extra/direction_x.dart';

class ActionsBar extends StatelessWidget {
  final Color? color;
  final Feed _feed;
  final double start, end, top, bottom;
  const ActionsBar(
    this._feed, {
    super.key,
    this.start = 58,
    this.end = 12,
    this.top = 16,
    this.bottom = 6,
    this.color,
  });

  @override
  Widget build(BuildContext _) {
    final feed = _feed;
    return ReactionBuilder(feed, (context, stats, status) {
      final iSave = status.iSave;
      final iLike = status.iLike;
      final iRepost = status.iRepost;

      return DirectionX(
        padding: EdgeInsetsDirectional.fromSTEB(start, top, end, bottom),
        children: [
          // --- Left group: engagement actions ---
          DirectionX(
            spacing: 24,
            children: [
              // Comment
              ActionButton(
                iconColor: color,
                textColor: color,
                label: stats.reply,
                icon: 'comment.png',
                onPressed: () => context.openById(routes.comment, feed.id),
              ),

              // Repost
              ActionButton(
                active: iRepost,
                textColor: color,
                icon: Icons.autorenew_rounded,
                label: stats.repost + stats.quote,
                iconColor: iRepost ? Colors.green : color,
                onPressed: () => context.openRepost(feed, iRepost),
              ),

              // Like
              ActionButton(
                active: iLike,
                textColor: color,
                label: stats.like,
                icon: iLike ? Icons.favorite : Icons.favorite_border,
                iconColor: iLike ? Colors.redAccent : color,
                onPressed: () => actrl.toggleFavorite(feed, iLike),
              ),

              // Views
              ActionButton(
                iconColor: color,
                textColor: color,
                label: stats.view,
                icon: Icons.remove_red_eye_outlined,
              ),
            ],
          ),
          const Spacer(),

          // --- Right group: secondary actions ---
          DirectionX(
            spacing: 12,
            children: [
              ActionButton(
                active: iSave,
                textColor: color,
                iconColor: iSave ? Colors.blueAccent : color,
                onPressed: () => actrl.toggleBookmark(feed, iSave),
                icon: iSave ? Icons.bookmark : Icons.bookmark_border_rounded,
              ),

              // Share
              ActionButton(
                iconColor: color,
                textColor: color,
                icon: 'share.png',
                onPressed: () => context.openShare(feed, status.iSave),
              ),
            ],
          ),
          // Save
        ],
      );
    });
  }
}
