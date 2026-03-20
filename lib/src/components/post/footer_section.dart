import 'package:flutter/material.dart';
import 'package:semesta/app/models/feed.dart';
import 'package:semesta/public/extensions/context_extension.dart';
import 'package:semesta/public/extensions/date_time_extension.dart';
import 'package:semesta/public/helpers/feed_view.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/src/components/info/data_builder.dart';
import 'package:semesta/src/widgets/main/action_button.dart';
import 'package:semesta/src/widgets/extra/animated_count.dart';
import 'package:semesta/src/widgets/extra/line.dart';
import 'package:semesta/src/widgets/extra/d_x.dart';
import 'package:semesta/src/widgets/extra/d_y.dart';

class FooterSection extends StatelessWidget {
  final Feed _feed;
  const FooterSection(this._feed, {super.key});

  @override
  Widget build(BuildContext _) {
    final padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 8);

    return ReactionBuilder(_feed, (context, stats, status) {
      final iSave = status.iSave;
      final iLike = status.iLike;
      final iRepost = status.iRepost;

      final view = stats.view;
      final repost = stats.repost;
      final like = stats.like;
      final save = stats.save;
      final quote = stats.quote;

      final has = repost > 0 || quote > 0 || like > 0 || save > 0;

      return DY(
        children: [
          DY(
            children: [
              DX(
                spacing: 4,
                padding: padding,
                children: [
                  Text(
                    '${_feed.createdAt?.format('h:mm a · dd MMMM yyyy')}',
                    style: TextStyle(color: context.outline),
                  ),

                  if (view > 0) ...[
                    Text('·', style: TextStyle(color: context.outline)),

                    AnimatedCount(view, kind: FeedKind.view, detailed: true),
                  ],
                ],
              ),
              const Line(),

              DX(
                spacing: 12,
                padding: padding,
                children: [
                  AnimatedCount(repost, kind: FeedKind.repost, onTap: () {}),
                  AnimatedCount(quote, kind: FeedKind.quote, onTap: () {}),
                  AnimatedCount(like, kind: FeedKind.like),
                  AnimatedCount(save, kind: FeedKind.save),
                ],
              ),

              if (has) const Line(),

              DX(
                padding: padding,
                mainAlignment: MainAxisAlignment.spaceAround,
                children: [
                  // Comment
                  ActionButton(
                    icon: 'comment.png',
                    onPressed: () => context.openById(routes.comment, _feed.id),
                  ),

                  // Repost
                  ActionButton(
                    icon: Icons.autorenew_rounded,
                    iconColor: iRepost ? Colors.redAccent : null,
                    active: iRepost,
                    onPressed: () => context.openRepost(_feed, iRepost),
                  ),

                  // Like
                  ActionButton(
                    icon: iLike ? Icons.favorite : Icons.favorite_border,
                    active: iLike,
                    iconColor: iLike ? Colors.redAccent : null,
                    onPressed: () => actrl.toggleFavorite(_feed, iLike),
                  ),

                  ActionButton(
                    icon: iSave
                        ? Icons.bookmark
                        : Icons.bookmark_border_rounded,
                    iconColor: iSave ? Colors.blueAccent : null,
                    active: iSave,
                    onPressed: () => actrl.toggleBookmark(_feed, iSave),
                  ),

                  // Share
                  ActionButton(
                    icon: 'share.png',
                    onPressed: () => context.openShare(_feed, iSave),
                  ),
                ],
              ),
            ],
          ),

          const Line(),
        ],
      );
    });
  }
}
