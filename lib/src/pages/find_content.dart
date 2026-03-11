import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:semesta/app/controllers/cached_controller.dart';
import 'package:semesta/public/extensions/array_extension.dart';
import 'package:semesta/public/extensions/context_extension.dart';
import 'package:semesta/public/functions/custom_toast.dart';
import 'package:semesta/public/helpers/audit_view.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/public/helpers/utils_helper.dart';
import 'package:semesta/public/utils/type_def.dart';
import 'package:semesta/src/components/global/items_builder.dart';
import 'package:semesta/src/components/layout/_page.dart';
import 'package:semesta/src/components/layout/bar_sliver.dart';
import 'package:semesta/src/components/layout/header_pinable.dart';
import 'package:semesta/src/components/user/user_suggestion_tile.dart';

class FindContentPage extends StatefulWidget {
  const FindContentPage({super.key});

  @override
  State<FindContentPage> createState() => _FindContentPageState();
}

class _FindContentPageState extends State<FindContentPage> {
  final _fetched = uctrl.loadSuggestions;
  Cacher<AuthedView> get _states {
    return uctrl.stateFor(
      getKey(id: pctrl.currentUid, screen: Screen.suggestion),
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _load([bool retry = false]) {
    if (retry) {
      uctrl.retry(fetch: _fetched, apply: _apply);
      return;
    }

    uctrl.loadStart(
      fetch: _fetched,
      apply: _apply,
      onError: () => _showError('Failed to load data'),
    );
  }

  AsWait _onLoad([bool more = true]) async {
    if (more) {
      return uctrl.loadMore(
        fetch: _fetched,
        apply: (items) => _apply(items, PagedType.more),
        onError: () => _showError('Failed to load more'),
      );
    }

    return uctrl.loadLatest(
      fetch: () => uctrl.loadSuggestions(size: 100),
      apply: (items) => _apply(items, PagedType.end),
      onError: () => _showError('Failed to refresh'),
    );
  }

  @override
  Widget build(BuildContext context) => Obx(
    () => PageLayout(
      content: ItemsBuilder(
        nil: _states.isEmpty,
        counter: _states.length,
        error: uctrl.error.value,
        loading: uctrl.anyLoading,
        message: "There's no users yet.",
        loadingNext: uctrl.loadingMore.value,
        onMore: _onLoad,
        onRefresh: () => _onLoad(false),
        onRetry: () => _load(true),
        builder: (_, index) => UserSuggestionTile(_states[index].author),
        children: [
          TopBarSliver(
            middle: Text(
              'Search',
              style: context.tl?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),

          SliverToBoxAdapter(child: const SizedBox(height: 8)),

          HeaderPinable(
            pinned: true,
            builder: (min, max, _) => Container(
              color: context.card,
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TextField(
                  readOnly: true,
                  decoration: InputDecoration(
                    hintText: "Search",
                    border: InputBorder.none,
                    icon: Icon(Icons.search, color: context.secondary),
                  ),
                  onTap: () {
                    print('object');
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  void _apply(List<AuthedView> items, [PagedType type = PagedType.start]) {
    final session = type == PagedType.end
        ? uctrl.refreshSeed
        : uctrl.sessionSeed;
    final ranked = items.rankFeed(session);

    return switch (type) {
      PagedType.start => _states.set(ranked),
      PagedType.more => _states.append(ranked),
      PagedType.end => _states.set(ranked),
    };
  }

  void _showError(String title) {
    if (!mounted) return;

    final errorMessage = uctrl.error.value ?? 'Unknown error';
    CustomToast.error(errorMessage, title: title);
  }
}
