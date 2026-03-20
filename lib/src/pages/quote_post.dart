import 'package:flutter/material.dart';
import 'package:semesta/app/models/feed.dart';
import 'package:semesta/src/components/composer/generic_composer.dart';
import 'package:semesta/src/components/info/data_builder.dart';

class QuotePostPage extends StatelessWidget {
  final String _pid;
  const QuotePostPage(this._pid, {super.key});

  @override
  Widget build(BuildContext _) => FeedBuilder(
    _pid,
    (_, feed) => GenericComposer(Create.quote, parent: feed),
  );
}
