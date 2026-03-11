import 'package:flutter/material.dart';
import 'package:semesta/app/models/feed.dart';
import 'package:semesta/src/components/composer/generic_composer.dart';
import 'package:semesta/src/pages/create_post.dart';

class CommnetPostPage extends StatelessWidget {
  final String _pid;
  const CommnetPostPage(this._pid, {super.key});

  @override
  Widget build(BuildContext _) {
    return FeedBuilder(
      _pid,
      (feed) => GenericComposer(Create.reply, parent: feed),
    );
  }
}
