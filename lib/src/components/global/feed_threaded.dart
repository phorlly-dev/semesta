import 'package:flutter/widgets.dart';
import 'package:semesta/app/models/feed.dart';
import 'package:semesta/public/extensions/model_extension.dart';
import 'package:semesta/public/helpers/audit_view.dart';
import 'package:semesta/public/helpers/feed_view.dart';
import 'package:semesta/src/components/global/card_skeleton.dart';
import 'package:semesta/src/components/info/commented_context.dart';
import 'package:semesta/src/components/info/core_post_card.dart';
import 'package:semesta/src/components/info/data_builder.dart';
import 'package:semesta/src/components/info/quoted_context.dart';
import 'package:semesta/src/components/info/reposted_banner.dart';

class FeedThreaded extends StatelessWidget {
  final FeedView _view;
  final bool profiled;
  final RenderStyle style;
  const FeedThreaded(
    this._view, {
    super.key,
    this.profiled = false,
    this.style = RenderStyle.threaded,
  });

  @override
  Widget build(BuildContext _) => WriterBuilder(
    _view.feed,
    loadingState: const CardSkeleton(),
    (_, stats, status) {
      final uid = _view.uid;
      final model = _view.feed;
      final state = WriterView(feed: stats, author: status);

      final banner = RepostedBanner(model.toTarget, uid: uid);
      return switch (model.type) {
        Create.quote => CorePostCard(
          state,
          uid: uid,
          above: banner,
          profiled: profiled,
          middle: QuotedContext(model.repost),
        ),

        Create.reply => CommentedContext(
          model.reply,
          profiled: profiled,
          style: style,
        ),

        Create.post => CorePostCard(
          state,
          uid: uid,
          above: banner,
          profiled: profiled,
        ),
      };
    },
  );
}
