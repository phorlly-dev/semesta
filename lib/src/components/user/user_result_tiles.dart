import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:semesta/app/models/mention.dart';
import 'package:semesta/app/models/search.dart';
import 'package:semesta/public/extensions/context_extension.dart';
import 'package:semesta/public/functions/func_helper.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/public/helpers/params_helper.dart';
import 'package:semesta/public/utils/type_def.dart';
import 'package:semesta/src/components/info/data_helper.dart';
import 'package:semesta/src/components/layout/sameple_header.dart';
import 'package:semesta/src/widgets/extra/animated_avatar.dart';
import 'package:semesta/src/widgets/extra/line.dart';
import 'package:semesta/src/widgets/main/animated.dart';

class UserResultTiles extends StatefulWidget {
  final int size;
  final bool loading;
  final ValueNotifier<List<Mention>> _people;
  const UserResultTiles(
    this._people, {
    super.key,
    this.size = 20,
    this.loading = false,
  });

  @override
  State<UserResultTiles> createState() => _UserResultTilesState();
}

class _UserResultTilesState extends State<UserResultTiles> {
  final _items = nilA<Mention>();
  late final PgCtrl<Mention> _ctrl;

  @override
  void initState() {
    super.initState();
    _items.assignAll(widget._people.value);
    widget._people.addListener(_onPeopleChanged);

    _ctrl = paging<Mention>(_items);
  }

  void _onPeopleChanged() {
    _items.assignAll(widget._people.value);
    _ctrl.refresh();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext _) {
    if (_items.isEmpty && !widget.loading) {
      return SliverToBoxAdapter(child: const SizedBox.shrink());
    }

    return PagingListener(
      controller: _ctrl,
      builder: (_, state, fetchNextPage) => PagedSliverList<int, Mention>(
        state: state,
        fetchNextPage: fetchNextPage,
        builderDelegate: PagedChildBuilderDelegate(
          itemBuilder: (context, item, _) => Animated(
            child: SamepleHeader(
              spacing: 24,
              padding: EdgeInsets.only(left: 16, top: 8),
              leading: AnimatedAvatar(
                MediaSource.network(item.url),
                padding: EdgeInsets.only(top: 6),
              ),
              children: [
                DisplayName(item.name),
                Username(item.uname),

                const SizedBox(height: 8),
                const Line(),
              ],
            ),
            onTap: () async {
              await context.openProfile(item.id, false);
              await manager.setRecent(
                RecentSearch(
                  id: item.id,
                  url: item.url,
                  name: item.uname,
                  type: RecentType.user,
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
    widget._people.removeListener(_onPeopleChanged);
    _ctrl.dispose();
  }
}
