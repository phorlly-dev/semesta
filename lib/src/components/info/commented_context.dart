import 'package:flutter/widgets.dart';
import 'package:semesta/app/models/feed.dart';
import 'package:semesta/public/extensions/model_extension.dart';
import 'package:semesta/public/helpers/audit_view.dart';
import 'package:semesta/src/components/info/core_post_card.dart';
import 'package:semesta/src/components/info/data_builder.dart';
import 'package:semesta/src/components/info/referenced_to_post.dart';
import 'package:semesta/src/components/info/reposted_banner.dart';
import 'package:semesta/src/widgets/extra/direction_y.dart';

enum RenderStyle {
  threaded, // connected to parent
  reference, // standalone activity
}

class CommentedContext extends StatelessWidget {
  final Feed _content;
  final String? uid;
  final bool profiled, hasActions;
  final RenderStyle style;
  final double start, end;
  const CommentedContext(
    this._content, {
    super.key,
    this.uid,
    this.profiled = false,
    this.style = RenderStyle.threaded,
    this.hasActions = true,
    this.start = 50,
    this.end = 360,
  });

  @override
  Widget build(BuildContext _) {
    return WriterBuilder(_content, primary: false, (_, stats, status) {
      final state = WriterView(feed: stats, author: status);
      final banner = RepostedBanner(_content.toTarget, uid: status.id);
      return switch (style) {
        RenderStyle.reference => CorePostCard(
          state,
          profiled: profiled,
          above: banner,
          reference: ReferencedToPost(stats.uid),
        ),

        RenderStyle.threaded => DirectionY(
          children: [
            CorePostCard(
              state,
              primary: true,
              end: end,
              start: start,
              uid: stats.uid,
              profiled: profiled,
              ratio: 1.12,
              above: banner,
            ),

            if (hasActions) CorePostCard(state, profiled: profiled, uid: uid),
          ],
        ),
      };
    });
  }
}
