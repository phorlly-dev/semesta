import 'package:flutter/material.dart';
import 'package:semesta/app/models/mention.dart';
import 'package:semesta/public/extensions/context_extension.dart';
import 'package:semesta/public/helpers/params_helper.dart';
import 'package:semesta/src/components/info/data_builder.dart';
import 'package:semesta/src/components/info/data_helper.dart';
import 'package:semesta/src/components/layout/sameple_header.dart';
import 'package:semesta/src/widgets/extra/animated_avatar.dart';
import 'package:semesta/src/widgets/extra/animated_loader.dart';
import 'package:semesta/src/widgets/extra/line.dart';
import 'package:semesta/src/widgets/extra/d_x.dart';
import 'package:semesta/src/widgets/extra/d_y.dart';

class MentiionPanel extends StatelessWidget {
  final String value;
  final bool loading;
  final ValueChanged<String>? onSelected;
  final ValueNotifier<List<Mention>> _mentions;
  const MentiionPanel(
    this._mentions, {
    super.key,
    this.onSelected,
    this.value = '',
    this.loading = false,
  });

  @override
  Widget build(BuildContext _) => ValueListenableBuilder(
    valueListenable: _mentions,
    builder: (context, items, child) {
      if (loading && items.isEmpty) {
        return const AnimatedLoader(cupertino: true);
      }

      if (items.isEmpty && !loading && value.isNotEmpty) {
        return ListTile(
          leading: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: context.primary,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.search, color: Colors.white),
          ),
          title: DisplayName("Find who you's looking for"),
          subtitle: Text('Search for the person you want to mention'),
          onTap: () => onSelected?.call(value),
        );
      }

      return ListView.builder(
        itemCount: items.length,
        itemBuilder: (_, i) {
          final item = items[i];
          final mention = '@${item.uname}';

          return InkWell(
            child: DY(
              color: context.card,
              size: MainAxisSize.min,
              padding: EdgeInsets.only(left: 16, top: 8),
              children: [
                FollowBuilder(item.id, (_, _, status) {
                  final label = status.banner;
                  if (label.isEmpty) return const SizedBox.shrink();

                  return FollowBanner(title: label, start: 24);
                }),

                SamepleHeader(
                  spacing: 24,
                  padding: EdgeInsets.only(),
                  leading: AnimatedAvatar(
                    padding: EdgeInsets.only(top: 6),
                    MediaSource.network(item.url),
                  ),
                  children: [
                    DX(
                      children: [
                        DisplayName(item.name),

                        if (item.verified) ...[
                          const SizedBox(width: 4),
                          Icon(
                            Icons.verified,
                            size: 14,
                            color: context.primary,
                          ),
                        ],
                      ],
                    ),

                    Username(item.uname),
                    const SizedBox(height: 8),
                    const Line(),
                  ],
                ),
              ],
            ),
            onTap: () => onSelected?.call(mention),
          );
        },
      );
    },
  );
}
