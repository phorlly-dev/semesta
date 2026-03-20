import 'package:flutter/material.dart';
import 'package:semesta/app/models/hashtag.dart';
import 'package:semesta/public/extensions/context_extension.dart';
import 'package:semesta/public/extensions/model_extension.dart';
import 'package:semesta/src/components/info/data_helper.dart';
import 'package:semesta/src/widgets/extra/animated_loader.dart';
import 'package:semesta/src/widgets/extra/line.dart';
import 'package:semesta/src/widgets/extra/d_y.dart';

class HashtagPanel extends StatelessWidget {
  final String value;
  final bool loading;
  final ValueNotifier<List<Hashtag>> hashtags;
  final ValueChanged<String>? onSelected;
  const HashtagPanel({
    super.key,
    this.onSelected,
    this.value = '',
    this.loading = false,
    required this.hashtags,
  });

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: hashtags,
    builder: (_, items, child) {
      if (loading && items.isEmpty) {
        return const AnimatedLoader(cupertino: true);
      }

      if (items.isEmpty && !loading && value.isNotEmpty) {
        return ListTile(
          title: DisplayName(value),
          onTap: () => onSelected?.call(value),
        );
      }

      return ListView.builder(
        itemCount: items.length,
        itemBuilder: (_, i) {
          final item = items[i];
          final hashtag = '#${item.name}';

          return InkWell(
            child: DY(
              color: context.card,
              margin: EdgeInsets.only(left: 16, top: 12),
              children: [
                DisplayName(hashtag),
                if (item.trending)
                  Text(
                    'Trending',
                    style: context.bm?.copyWith(color: context.outline),
                  ),

                const SizedBox(height: 8),
                const Line(),
              ],
            ),
            onTap: () => onSelected?.call(hashtag),
          );
        },
      );
    },
  );
}
