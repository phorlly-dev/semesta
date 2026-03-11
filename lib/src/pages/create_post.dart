import 'package:flutter/material.dart';
import 'package:semesta/app/models/feed.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/src/components/composer/generic_composer.dart';

class CreatePostPage extends StatelessWidget {
  const CreatePostPage({super.key});

  @override
  Widget build(BuildContext _) => GenericComposer(Create.post);
}

class FeedBuilder extends StatelessWidget {
  final String _pid;
  final Widget Function(Feed? feed) _builder;
  const FeedBuilder(this._pid, this._builder, {super.key});

  @override
  Widget build(BuildContext _) => FutureBuilder(
    future: pctrl.loadFeed(_pid),
    builder: (_, snapshot) => _builder(snapshot.data),
  );
}
