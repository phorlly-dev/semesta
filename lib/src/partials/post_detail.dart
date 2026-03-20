import 'package:flutter/material.dart';
import 'package:semesta/app/models/feed.dart';
import 'package:semesta/public/extensions/model_extension.dart';
import 'package:semesta/src/components/global/animated_card.dart';
import 'package:semesta/src/components/info/commented_context.dart';
import 'package:semesta/src/components/info/data_builder.dart';
import 'package:semesta/src/components/info/quoted_context.dart';
import 'package:semesta/src/components/post/content_section.dart';
import 'package:semesta/src/components/post/footer_section.dart';
import 'package:semesta/src/components/post/header_section.dart';
import 'package:semesta/src/widgets/extra/d_y.dart';

class PostDetail extends StatelessWidget {
  final Feed _post;
  const PostDetail(this._post, {super.key});

  @override
  Widget build(BuildContext _) => WriterBuilder(
    _post,
    loadingState: const AnimatedCard(),
    (_, state, _, _) => DY(
      children: [
        if (_post.hasComment) _CommentedView(_post.pid),

        HeaderSection(state),
        ContentSection(_post),

        if (_post.hasQuote) ...[
          QuotedContext(_post, start: 12, end: 8),
          const SizedBox(height: 4),
        ],

        FooterSection(_post),
      ],
    ),
  );
}

class _CommentedView extends StatelessWidget {
  final String _pid;
  const _CommentedView(this._pid);

  @override
  Widget build(BuildContext _) => FeedBuilder(
    _pid,
    loadingState: const SizedBox.shrink(),
    (_, feed) => CommentedContext(feed, hasActions: false, end: 388),
  );
}
