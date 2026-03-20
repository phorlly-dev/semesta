import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:semesta/app/models/author.dart';
import 'package:semesta/app/models/feed.dart';
import 'package:semesta/app/models/stats.dart';
import 'package:semesta/app/models/status.dart';
import 'package:semesta/public/extensions/controller_extension.dart';
import 'package:semesta/public/helpers/audit_view.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/src/widgets/extra/animated_loader.dart';

typedef StateBuilder<Stats, Status> =
    Widget Function(BuildContext context, Stats stats, Status status);
typedef ItemBuilder<T> = Widget Function(BuildContext context, T item);
typedef AssistBuilder<State, Stats, Status> =
    Widget Function(
      BuildContext context,
      State state,
      Stats stats,
      Status status,
    );

class FollowBuilder extends StatelessWidget {
  final String _uid;
  final bool streamed;
  final StateBuilder<Follow, FollowView> _builder;
  const FollowBuilder(
    this._uid,
    this._builder, {
    super.key,
    this.streamed = false,
  });

  @override
  Widget build(BuildContext context) {
    if (streamed) {
      return StreamBuilder(
        stream: actrl.friendship$(_uid),
        builder: (_, snapshot) {
          final data = snapshot.data ?? const FollowYou();
          return _builder(context, data.stats, data.status);
        },
      );
    }

    return Obx(() {
      final data = uctrl.followsFor(_uid).value ?? const FollowYou();
      return _builder(context, data.stats, data.status);
    });
  }
}

class ReactionBuilder extends StatelessWidget {
  final Feed _post;
  final bool streamed;
  final StateBuilder<StatsCount, ReactionView> _builder;
  const ReactionBuilder(
    this._post,
    this._builder, {
    super.key,
    this.streamed = false,
  });

  @override
  Widget build(BuildContext context) {
    if (streamed) {
      return StreamBuilder(
        stream: actrl.favorite$(_post),
        builder: (_, snapshot) {
          final data = snapshot.data ?? const FeedStats();
          return _builder(context, data.stats, data.status);
        },
      );
    }

    return Obx(() {
      final data = actrl.reactsFor(_post).value ?? const FeedStats();
      return _builder(context, data.stats, data.status);
    });
  }
}

class WriterBuilder extends StatelessWidget {
  final Feed _post;
  final bool primary;
  final Widget? loadingState;
  final AssistBuilder<WriterView, Feed, Author> _builder;
  const WriterBuilder(
    this._post,
    this._builder, {
    super.key,
    this.loadingState,
    this.primary = true,
  });

  @override
  Widget build(BuildContext _) => FutureBuilder(
    future: pctrl.loadWriter(_post, primary),
    builder: (context, snapshot) {
      if (!snapshot.hasData) return _LoadingState(loadingState);

      final state = snapshot.data!;
      return _builder(context, state, state.feed, state.author);
    },
  );
}

class FeedBuilder extends StatelessWidget {
  final String _pid;
  final Widget? loadingState;
  final ItemBuilder<Feed> _builder;
  const FeedBuilder(this._pid, this._builder, {super.key, this.loadingState});

  @override
  Widget build(BuildContext _) => FutureBuilder(
    future: pctrl.loadFeed(_pid),
    builder: (context, snapshot) {
      if (!snapshot.hasData) return _LoadingState(loadingState);
      return _builder(context, snapshot.data!);
    },
  );
}

class AuthorBuilder extends StatelessWidget {
  final String _uid, username;
  final Widget? loadingState;
  final ItemBuilder<Author> _builder;
  const AuthorBuilder(
    this._uid,
    this._builder, {
    super.key,
    this.loadingState,
    this.username = '',
  });

  @override
  Widget build(BuildContext _) => FutureBuilder(
    future: uctrl.loadUser(_uid, username),
    builder: (context, snapshot) {
      if (!snapshot.hasData) return _LoadingState(loadingState);
      return _builder(context, snapshot.data!);
    },
  );
}

class _LoadingState extends StatelessWidget {
  final Widget? _loading;
  const _LoadingState(this._loading);

  @override
  Widget build(BuildContext _) {
    return _loading ?? const AnimatedLoader(cupertino: true);
  }
}
