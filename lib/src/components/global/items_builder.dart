import 'package:flutter/material.dart';
import 'package:lazy_load_scrollview/lazy_load_scrollview.dart';
import 'package:semesta/public/extensions/string_extension.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/public/utils/type_def.dart';
import 'package:semesta/src/components/global/animated_card.dart';
import 'package:semesta/src/components/layout/list_scrollable.dart';
import 'package:semesta/src/widgets/extra/occurred_error.dart';
import 'package:semesta/src/widgets/extra/empty_data.dart';

class ItemsBuilder extends StatelessWidget {
  final int counter;
  final String keyId;
  final IndexedWidgetBuilder builder;
  final List<Widget> children;
  final bool loading, loadingNext, hasParent, nil, grid, scrollable;
  final AsDef? onRefresh;
  final ScrollController? scroller;
  final VoidCallback onMore;
  final VoidCallback? onRetry;
  final String? message, error;
  const ItemsBuilder({
    super.key,
    this.grid = false,
    this.nil = false,
    this.loading = false,
    this.scrollable = true,
    this.loadingNext = false,
    this.onRetry,
    this.scroller,
    this.onRefresh,
    this.message,
    this.error,
    this.keyId = '',
    this.counter = 1,
    required this.onMore,
    required this.builder,
    this.children = const [],
    this.hasParent = false,
  });

  @override
  Widget build(BuildContext _) => LazyLoadScrollView(
    scrollOffset: 180,
    onEndOfPage: onMore,
    isLoading: loadingNext,
    child: _scrollView,
  );

  Widget get _scrollView {
    final scrollView = ListScrollable(
      hasParent: hasParent,
      controller: scroller,
      scrollable: scrollable,
      margin: grid ? null : const EdgeInsets.only(bottom: 16, top: 8),
      padding: grid
          ? const EdgeInsets.symmetric(vertical: 8, horizontal: 6)
          : null,
      children: _slivers,
    );

    if (onRefresh != null) {
      return RefreshIndicator(
        onRefresh: () => Wait.sync(() => onRefresh!()),
        child: scrollView,
      );
    }

    return scrollView;
  }

  List<Widget> get _slivers => [
    if (keyId.isNotEmpty)
      SliverToBoxAdapter(
        key: dctrl.stateFor(keyId),
        child: const SizedBox.shrink(),
      ),

    ...children,
    ..._options,

    _sliver,
  ];

  Widget get _sliver {
    if (grid) {
      return SliverGrid(
        delegate: _delegate,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 4.2,
          crossAxisSpacing: 4.2,
          childAspectRatio: .89,
        ),
      );
    }

    return SliverList(delegate: _delegate);
  }

  SliverChildBuilderDelegate get _delegate {
    return SliverChildBuilderDelegate(builder, childCount: counter);
  }

  List<Widget> get _options {
    final options = [
      if (loading && nil) const AnimatedCard(),
      if (error.notNil) OccurredError(onRetry: onRetry, message: error),
      if (nil && !loading) EmptyData(message ?? "There's no data yet."),
    ];

    return options.map((e) => SliverFillRemaining(child: e)).toList();
  }
}
