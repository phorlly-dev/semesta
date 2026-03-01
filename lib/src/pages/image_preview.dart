import 'package:flutter/material.dart';
import 'package:semesta/public/extensions/array_extension.dart';
import 'package:semesta/public/extensions/model_extension.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/src/partials/imaged_preview.dart';
import 'package:semesta/src/widgets/main/data_binder.dart';

class ImagePreviewPage extends StatelessWidget {
  final String _pid;
  final int index;
  const ImagePreviewPage(this._pid, {super.key, this.index = 0});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: pctrl.loadFeed(_pid),
      builder: (_, snapshot) {
        final data = snapshot.data;
        final media = data?.media;

        return DataBinder(
          nil: media.nil,
          loading: data.nil,
          message: 'No media available',
          child: ImagedPreview(
            id: _pid,
            media.changable(),
            initIndex: index,
            media: media.changable(false),
          ),
        );
      },
    );
  }
}
