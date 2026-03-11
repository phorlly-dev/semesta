import 'package:flutter/material.dart';
import 'package:semesta/app/models/feed.dart';
import 'package:semesta/public/extensions/model_extension.dart';
import 'package:semesta/src/components/global/media_gallery.dart';
import 'package:semesta/src/components/global/text_expandable.dart';
import 'package:semesta/src/components/info/referenced_to_post.dart';
import 'package:semesta/src/widgets/extra/direction_y.dart';

class ContentSection extends StatelessWidget {
  final Feed _post;
  const ContentSection(this._post, {super.key});

  @override
  Widget build(BuildContext _) => DirectionY(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    children: [
      if (_post.hasComment) ...[
        const SizedBox(height: 4),
        ReferencedToPost(_post.uid),
      ],

      if (_post.title.isNotEmpty) ...[
        const SizedBox(height: 4),
        TextExpandable(_post.title),
      ],

      if (_post.media.isNotEmpty) ...[
        const SizedBox(height: 8),
        MediaGallery(_post.media, id: _post.id, start: 0, end: 0),
      ],
    ],
  );
}
