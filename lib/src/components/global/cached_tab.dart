import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:semesta/public/extensions/array_extension.dart';
import 'package:semesta/public/functions/custom_toast.dart';
import 'package:semesta/app/controllers/cached_controller.dart';
import 'package:semesta/public/helpers/class_helper.dart';
import 'package:semesta/public/utils/type_def.dart';
import 'package:semesta/src/components/global/items_builder.dart';

typedef Load<T> = Def<List<T>>;

class CachedTab<T extends HasAttributes> extends StatefulWidget {
  final String keyId;
  final Cacher<T> cache;
  final ICachedController<T> controller;
  final bool grid, autoLoad, scrollable;

  final Load<T> onInit;
  final Load<T> onMore;
  final Load<T>? onRefresh;

  final ScrollController? scroller;

  final String message;
  final Defo<T, Widget> builder;
  final List<Widget> children;

  const CachedTab({
    super.key,
    this.scroller,
    required this.cache,
    required this.onMore,
    required this.onInit,
    this.onRefresh,
    required this.controller,
    required this.builder,
    this.grid = false,
    this.autoLoad = true,
    this.keyId = '',
    this.scrollable = true,
    this.message = 'No data available',
    this.children = const [],
  });

  @override
  State<CachedTab<T>> createState() => _CachedTabState<T>();
}

class _CachedTabState<T extends HasAttributes> extends State<CachedTab<T>> {
  @override
  void initState() {
    if (widget.autoLoad) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _load());
    }
    super.initState();
  }

  void _load([bool retry = false]) {
    final init = widget.onInit;
    final ctrl = widget.controller;

    if (retry) {
      ctrl.retry(fetch: init, apply: (items) => _apply(items, false));
      return;
    }

    ctrl.loadStart(
      fetch: init,
      apply: (items) => _apply(items, false),
      onError: () => _showError('Failed to load data'),
    );
  }

  AsWait _handler([bool more = true]) {
    final ctrl = widget.controller;
    if (more) {
      return ctrl.loadMore(
        fetch: widget.onMore,
        apply: (items) => _apply(items),
        onError: () => _showError('Failed to load more'),
      );
    }

    return ctrl.loadLatest(
      fetch: widget.onRefresh!,
      apply: (items) => _apply(items, false),
      onError: () => _showError('Failed to refresh'),
    );
  }

  @override
  Widget build(BuildContext _) => Obx(() {
    final ctrl = widget.controller;
    final items = widget.cache;

    return ItemsBuilder(
      // Scroll
      scroller: widget.scroller,
      scrollable: widget.scrollable,

      // State
      grid: widget.grid,
      keyId: widget.keyId,
      loading: ctrl.anyLoading,
      loadingNext: ctrl.loadingMore.value,

      // Data
      counter: items.length,
      nil: items.nil,
      builder: (_, idx) => widget.builder(items[idx]),

      // Empty and error state
      error: ctrl.error.value,
      message: widget.message,

      // Callbacks
      onMore: _handler,
      onRetry: () => _load(true),
      onRefresh: widget.onRefresh != null ? () => _handler(false) : null,

      children: widget.children,
    );
  });

  void _apply(List<T> items, [bool more = true]) {
    final cached = widget.cache;
    if (more) return cached.append(items);

    return cached.set(items);
  }

  void _showError(String title) {
    if (!mounted) return;

    final errorMessage = widget.controller.error.value ?? 'Unknown error';
    CustomToast.error(errorMessage, title: title);
  }
}
