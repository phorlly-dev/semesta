import 'package:flutter/material.dart';
import 'package:lazy_load_scrollview/lazy_load_scrollview.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/public/utils/type_def.dart';
import 'package:semesta/src/components/global/animated_card.dart';
import 'package:semesta/src/components/layout/list_scrollable.dart';
import 'package:semesta/src/widgets/sub/break_section.dart';
import 'package:semesta/src/widgets/sub/occurred_error.dart';
import 'package:semesta/src/widgets/sub/empty_data.dart';

class ItemsBuilder extends StatefulWidget {
  final int counter;
  final String keyId;
  final IndexedWidgetBuilder builder;
  final List<Widget> children;
  final bool loading, loadingNext, isEmpty, isGrid, isBreak, scrollable;
  final AsDef? onRefresh;
  final ScrollController? scroller;
  final VoidCallback onMore;
  final VoidCallback? onRetry;
  final String? message, hasError;
  const ItemsBuilder({
    super.key,
    this.isGrid = false,
    this.isBreak = false,
    this.isEmpty = false,
    this.loading = false,
    this.scrollable = true,
    this.loadingNext = false,
    this.onRetry,
    this.scroller,
    this.onRefresh,
    this.message,
    this.hasError,
    this.keyId = '',
    this.counter = 1,
    required this.onMore,
    required this.builder,
    this.children = const [],
  });

  @override
  State<ItemsBuilder> createState() => _ItemsBuilderState();
}

class _ItemsBuilderState extends State<ItemsBuilder>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return LazyLoadScrollView(
      scrollOffset: 180,
      onEndOfPage: widget.onMore,
      isLoading: widget.loadingNext,
      child: _scrollView,
    );
  }

  Widget get _scrollView {
    final scrollView = ListScrollable(
      controller: widget.scroller,
      scrollable: widget.scrollable,
      margin: widget.isGrid ? null : const EdgeInsets.only(bottom: 16, top: 8),
      padding: widget.isGrid
          ? const EdgeInsets.symmetric(vertical: 8, horizontal: 6)
          : null,
      children: _slivers,
    );

    if (widget.onRefresh != null) {
      return RefreshIndicator(
        onRefresh: () => widget.onRefresh!(),
        child: scrollView,
      );
    }

    return scrollView;
  }

  List<Widget> get _slivers => [
    SliverToBoxAdapter(
      key: dctrl.stateFor(widget.keyId),
      child: const SizedBox.shrink(),
    ),

    if (widget.isBreak) SliverToBoxAdapter(child: const BreakSection()),

    ...widget.children,

    _contentSliver,
  ];

  Widget get _contentSliver {
    if (widget.loading && widget.isEmpty) {
      return SliverFillRemaining(child: const AnimatedCard());
    }

    if (widget.isEmpty && !widget.loading) {
      return SliverFillRemaining(
        child: EmptyData(widget.message ?? "There's no data yet."),
      );
    }

    if (widget.hasError != null) {
      return SliverFillRemaining(
        child: OccurredError(onRetry: widget.onRetry, message: widget.hasError),
      );
    }

    if (widget.isGrid) {
      return SliverGrid(
        delegate: SliverChildBuilderDelegate(
          widget.builder,
          childCount: widget.counter,
        ),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 4.2,
          crossAxisSpacing: 4.2,
          childAspectRatio: .89,
        ),
      );
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        widget.builder,
        childCount: widget.counter,
      ),
    );
  }
}
