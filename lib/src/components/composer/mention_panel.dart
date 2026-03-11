import 'package:flutter/material.dart';
import 'package:semesta/app/models/mention.dart';
import 'package:semesta/public/extensions/context_extension.dart';
import 'package:semesta/public/helpers/params_helper.dart';
import 'package:semesta/src/components/info/data_builder.dart';
import 'package:semesta/src/components/info/data_helper.dart';
import 'package:semesta/src/components/layout/sameple_header.dart';
import 'package:semesta/src/widgets/extra/animated_avatar.dart';
import 'package:semesta/src/widgets/extra/animated_loader.dart';
import 'package:semesta/src/widgets/extra/direction_x.dart';
import 'package:semesta/src/widgets/extra/direction_y.dart';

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
  Widget build(BuildContext context) {
    final style = context.tm?.copyWith(overflow: TextOverflow.ellipsis);

    return ValueListenableBuilder(
      valueListenable: _mentions,
      builder: (_, items, child) {
        if (items.isEmpty && !loading) {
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
            title: Text("Find who you's looking for", style: style),
            subtitle: Text('Search for the person you want to mention'),
            onTap: () => onSelected?.call(value),
          );
        }

        return ListView.builder(
          itemCount: items.length,
          itemBuilder: (_, i) {
            final item = items[i];
            final mention = '@${item.uname}';

            return loading
                ? const AnimatedLoader(cupertino: true)
                : InkWell(
                    child: DirectionY(
                      size: MainAxisSize.min,
                      padding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      children: [
                        FollowBuilder(item.id, (_, _, status) {
                          final label = status.banner;
                          if (label.isEmpty) return const SizedBox.shrink();

                          return FollowBanner(title: label, start: 32);
                        }),
                        const SizedBox(height: 2),

                        SamepleHeader(
                          spacing: 24,
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          leading: AnimatedAvatar(
                            padding: EdgeInsets.only(top: 6),
                            MediaSource.network(item.url),
                          ),
                          children: [
                            DirectionX(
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
}
