import 'package:flutter/material.dart';
import 'package:semesta/src/components/info/data_builder.dart';
import 'package:semesta/src/partials/imaged_preview.dart';
import 'package:semesta/src/widgets/main/data_binder.dart';

class AvatarPreviewPage extends StatelessWidget {
  final String _uid;
  const AvatarPreviewPage(this._uid, {super.key});

  @override
  Widget build(BuildContext _) => AuthorBuilder(_uid, (_, item) {
    final media = item.media;
    return DataBinder(
      nil: media.url.isEmpty,
      message: 'No avatar available',
      child: ImagedPreview([media.url], media: [media.path]),
    );
  });
}
