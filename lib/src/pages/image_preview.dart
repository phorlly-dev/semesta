import 'package:flutter/material.dart';
import 'package:semesta/public/extensions/array_extension.dart';
import 'package:semesta/public/extensions/model_extension.dart';
import 'package:semesta/src/pages/create_post.dart';
import 'package:semesta/src/partials/imaged_preview.dart';
import 'package:semesta/src/widgets/main/data_binder.dart';

class ImagePreviewPage extends StatelessWidget {
  final String _pid;
  final int index;
  const ImagePreviewPage(this._pid, {super.key, this.index = 0});

  @override
  Widget build(BuildContext _) => FeedBuilder(_pid, (feed) {
    final media = feed?.media;
    return DataBinder(
      nil: media.nil,
      loading: feed.nil,
      message: 'No media available',
      child: ImagedPreview(
        id: _pid,
        media.changable(),
        initIndex: index,
        media: media.changable(false),
      ),
    );
  });
}
