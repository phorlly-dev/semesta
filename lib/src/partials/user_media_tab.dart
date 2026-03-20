import 'package:flutter/material.dart';
import 'package:semesta/public/extensions/context_extension.dart';
import 'package:semesta/public/helpers/feed_view.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/public/helpers/utils_helper.dart';
import 'package:semesta/public/utils/type_def.dart';
import 'package:semesta/src/components/global/cached_tab.dart';
import 'package:semesta/src/widgets/main/imaged_render.dart';

class UserMediaTab extends StatelessWidget {
  final String _uid;
  const UserMediaTab(this._uid, {super.key});

  Waits<FeedView> _data([int size = 20]) {
    return pctrl.loadUserMedia(_uid, size: size);
  }

  @override
  Widget build(BuildContext context) {
    final key = getKey(id: _uid, screen: Screen.media);
    return CachedTab(
      grid: true,
      controller: pctrl,
      cache: pctrl.statesFor(key),
      message: "There's no media yet.",
      onInit: _data,
      onMore: _data,
      onRefresh: () => _data(100),
      builder: (item) {
        final post = item.feed;
        return ImagedRender(
          post.media[0],
          size: 32,
          onTap: () => context.openPreview(routes.media, post.id, 0),
        );
      },
    );
  }
}
