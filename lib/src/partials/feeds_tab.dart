import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:semesta/public/extensions/array_extension.dart';
import 'package:semesta/public/extensions/controller_extension.dart';
import 'package:semesta/public/functions/custom_toast.dart';
import 'package:semesta/public/helpers/feed_view.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/public/helpers/utils_helper.dart';
import 'package:semesta/public/utils/type_def.dart';
import 'package:semesta/src/components/global/feed_threaded.dart';
import 'package:semesta/src/components/global/items_builder.dart';

class FeedsTab extends StatefulWidget {
  const FeedsTab({super.key});

  @override
  State<FeedsTab> createState() => _FeedsTabState();
}

class _FeedsTabState extends State<FeedsTab> {
  final _key = getKey();
  final _fetched = pctrl.loadMoreForYou;
  Cacher<FeedView> get _states => pctrl.statesFor(_key);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _load([bool retry = false]) async {
    if (retry) {
      pctrl.retry(fetch: _fetched, apply: (items) => _apply(items, false));
      return;
    }

    pctrl.loadStart(
      fetch: _fetched,
      apply: (items) => _apply(items, false),
      onError: () => _showError('Failed to load data'),
    );
  }

  AsWait _onMore() => pctrl.loadMore(
    fetch: _fetched,
    apply: _apply,
    onError: () => _showError('Failed to load more'),
  );

  @override
  Widget build(BuildContext _) => Obx(
    () => ItemsBuilder(
      keyId: _key,
      counter: _states.length,
      nil: _states.isEmpty,
      loading: pctrl.anyLoading,
      loadingNext: pctrl.loadingMore.value,
      message: "There's no posts yet.",
      error: pctrl.error.value,
      onMore: _onMore,
      onRefresh: pctrl.refreshPost,
      onRetry: () => _load(true),
      builder: (_, idx) => FeedThreaded(_states[idx]),
    ),
  );

  void _apply(List<FeedView> items, [bool more = true]) {
    final session = pctrl.sessionSeed;
    final ranked = items.rankFeed(session);

    if (more) return _states.append(ranked);

    return _states.set(ranked);
  }

  void _showError(String title) {
    if (!mounted) return;

    final errorMessage = pctrl.error.value ?? 'Unknown error';
    CustomToast.error(errorMessage, title: title);
  }
}
