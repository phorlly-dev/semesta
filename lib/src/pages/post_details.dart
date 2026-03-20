import 'package:flutter/material.dart';
import 'package:semesta/public/extensions/context_extension.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/src/components/global/animated_card.dart';
import 'package:semesta/src/components/info/data_builder.dart';
import 'package:semesta/src/components/layout/bar_sliver.dart';
import 'package:semesta/src/components/layout/_page.dart';
import 'package:semesta/src/partials/comments_list_view.dart';
import 'package:semesta/src/partials/post_detail.dart';
import 'package:semesta/src/widgets/main/option_button.dart';
import 'package:semesta/src/widgets/extra/line.dart';
import 'package:semesta/src/widgets/extra/d_y.dart';

class PostDetailsPage extends StatelessWidget {
  final String _pid;
  const PostDetailsPage(this._pid, {super.key});

  @override
  Widget build(BuildContext _) => FeedBuilder(
    _pid,
    loadingState: const AnimatedCard(),
    (context, item) => PageLayout(
      content: CommentsListView(
        _pid,
        children: [
          TopBarSliver(middle: Text('Post details'), pinned: true),

          SliverToBoxAdapter(child: const SizedBox(height: 8)),

          SliverToBoxAdapter(child: PostDetail(item)),
        ],
      ),
      footer: DY(
        size: MainAxisSize.min,
        children: [
          const Line(height: 0),
          OptionButton(
            'Post your reply',
            icon: Icons.read_more,
            canPop: false,
            onTap: () => context.openById(routes.comment, _pid),
          ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}
