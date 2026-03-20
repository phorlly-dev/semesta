import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:semesta/app/controllers/highlight_controller.dart';
import 'package:semesta/app/models/author.dart';
import 'package:semesta/public/functions/func_helper.dart';
import 'package:semesta/public/helpers/feed_view.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/public/helpers/params_helper.dart';
import 'package:semesta/public/utils/type_def.dart';
import 'package:semesta/src/components/layout/bar_sliver.dart';
import 'package:semesta/src/components/layout/list_scrollable.dart';
import 'package:semesta/src/components/info/search_props.dart';
import 'package:semesta/src/widgets/extra/animated_avatar.dart';
import 'package:semesta/src/widgets/extra/icon_menu.dart';
import 'package:semesta/src/widgets/main/option_button.dart';

class SearchContentPage extends StatefulWidget {
  const SearchContentPage({super.key});

  @override
  State<SearchContentPage> createState() => _SearchContentPageState();
}

class _SearchContentPageState extends State<SearchContentPage> {
  late final HighlightController _input;
  final _db = Debouncer();
  late final PgCtrl<Author> _ctrl;
  final _find = urepo.search();
  final _items = nilA<Author>();

  @override
  void initState() {
    super.initState();

    _input = grepo.input;
    _ctrl = paging<Author>(_items);

    _input.addListener(_onSearch);
    _find.syncSearch().listen((event) {
      _items.assignAll(event.items);

      if (event.key == 0) _ctrl.refresh();
    });
  }

  void _onSearch() {
    _db.run(() {
      _find.apply(
        (state) => state.copyWith(
          query: _input.text,
          page: 0,
          // attributesToRetrieve: ['name', 'uname'],
        ),
      );
      if (_input.text.isEmpty) {
        _items.clear();
        _ctrl.refresh();
      }
    });
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext _) => Obx(() {
    // final loading = grepo.loading.value;
    final element = grepo.element.value;

    return ListScrollable(
      hasParent: true,
      scrollable: element.isEmpty ? false : true,
      children: [
        TopBarSliver(
          pinned: true,
          lined: false,
          startWidth: 24,
          middle: SearchProps(
            input: _input,
            onChanged: (value) {
              if (value.isEmpty) grepo.onClose();
              grepo.onTypingChanged(value);
            },
          ),
        ),

        // element.isEmpty
        //     ? SearchedHistory(onSelected: (value) => _input.text = value)
        //     : UserResultTiles(grepo.mentions, loading: loading),
        SliverFillRemaining(
          child: PagingListener(
            controller: _ctrl,
            builder: (_, state, fetchNextPage) {
              if (_items.isEmpty) return const SizedBox.shrink();

              return PagedListView<int, Author>(
                state: state,
                fetchNextPage: fetchNextPage,
                builderDelegate: PagedChildBuilderDelegate(
                  itemBuilder: (context, item, index) {
                    return ListTile(
                      leading: AnimatedAvatar(
                        MediaSource.network(item.media.url),
                      ),
                      title: Text(item.name),
                      subtitle: Text(item.uname),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  });

  @override
  void dispose() {
    super.dispose();
    _input.clear();
    _find.dispose();
    grepo
      ..onClose()
      ..input.clear();
  }
}

// SliverToBoxAdapter(
//   child: QuerySuggestion(
//     _changable,
//     onSelected: (value) {
//       _input.text = value;
//       print(value);
//     },
//   ),
// ),

class QuerySuggestionTiles extends StatelessWidget {
  final String _value;
  final ValueChanged<String>? onSelected;
  const QuerySuggestionTiles(this._value, {super.key, this.onSelected});

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: OptionButton(
        _value,
        canPop: false,
        icon: IconMenu(padding: EdgeInsets.only(top: 4), icon: Icons.search),
        onTap: () => onSelected?.call(_value),
      ),
    );
    // InkWell(
    //   child: SamepleHeader(
    //     spacing: 42,
    //     padding: EdgeInsets.only(left: 24, top: 8),
    //     leading: IconMenu(padding: EdgeInsets.only(top: 4), icon: Icons.search),
    //     children: [
    //       DisplayName(_value),
    //       const SizedBox(height: 12),
    //       const Line(),
    //     ],
    //   ),
    //   onTap: () => onSelected?.call(_value),
    // );
  }
}
