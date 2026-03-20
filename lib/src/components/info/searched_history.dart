import 'package:flutter/material.dart';
import 'package:semesta/app/models/search.dart';
import 'package:semesta/public/extensions/context_extension.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/public/helpers/params_helper.dart';
import 'package:semesta/src/components/info/data_helper.dart';
import 'package:semesta/src/widgets/extra/animated_avatar.dart';
import 'package:semesta/src/widgets/extra/d_x.dart';
import 'package:semesta/src/widgets/extra/d_y.dart';
import 'package:semesta/src/widgets/extra/icon_menu.dart';
import 'package:semesta/src/widgets/extra/txt_btn.dart';

class SearchedHistory extends StatefulWidget {
  final ValueChanged<String>? onSelected;
  const SearchedHistory({super.key, this.onSelected});

  @override
  State<SearchedHistory> createState() => _SearchedHistoryState();
}

class _SearchedHistoryState extends State<SearchedHistory> {
  bool _editable = false;

  @override
  void initState() {
    super.initState();
    manager.getRecents();
  }

  @override
  Widget build(BuildContext _) => ValueListenableBuilder(
    valueListenable: manager.items,
    builder: (context, items, _) {
      if (items.isEmpty) {
        return SliverToBoxAdapter(child: const SizedBox.shrink());
      }

      return SliverFillRemaining(
        child: DY(
          padding: EdgeInsets.all(16),
          children: [
            DX(
              mainAlignment: MainAxisAlignment.spaceBetween,
              children: [
                DisplayName('Recent'),
                if (_editable) ...[
                  TxtBtn('Clear all', onClick: manager.clearRecent),
                  const SizedBox(width: 8),
                ],

                TxtBtn(
                  _editable ? 'Done' : 'Edit',
                  color: _editable ? context.onSurface : null,
                  onClick: () => setState(() => _editable = !_editable),
                ),
              ],
            ),
            const SizedBox(height: 8),

            SizedBox(
              height: 80, // enough for ~2 rows
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Wrap(
                  direction: Axis.vertical,
                  spacing: 8,
                  runSpacing: 6,
                  children: items.map((element) {
                    return _RecentChip(
                      element,
                      widget.onSelected,
                      editable: _editable,
                      onRemove: () => manager.removeRecent(element.name),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );

  @override
  void dispose() {
    super.dispose();
    manager.items.value = const [];
  }
}

class _RecentChip extends StatelessWidget {
  final bool editable;
  final RecentSearch _item;
  final VoidCallback? onRemove;
  final ValueChanged<String>? onClick;
  const _RecentChip(
    this._item,
    this.onClick, {
    this.editable = false,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final usered = _item.type == RecentType.user;
    return GestureDetector(
      child: DX(
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(20),
        ),
        size: MainAxisSize.min,
        mainAlignment: MainAxisAlignment.center,
        crossAlignment: CrossAxisAlignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        children: [
          if (usered) ...[
            AnimatedAvatar(MediaSource.network(_item.url), size: 20),
            const SizedBox(width: 6),
          ],

          Text(_item.name, style: context.ll),

          if (editable) ...[
            const SizedBox(width: 6),
            IconMenu(
              size: 16,
              icon: Icons.highlight_remove_rounded,
              color: context.secondary,
              onClick: onRemove,
            ),
          ],
        ],
      ),
      onTap: () async {
        if (usered) {
          await context.openProfile(_item.id, false);
        } else {
          onClick?.call(_item.name);
        }
      },
    );
  }
}
