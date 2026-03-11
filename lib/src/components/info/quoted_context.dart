import 'package:flutter/material.dart';
import 'package:semesta/app/models/feed.dart';
import 'package:semesta/public/extensions/context_extension.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/public/helpers/params_helper.dart';
import 'package:semesta/src/components/global/text_expandable.dart';
import 'package:semesta/src/components/global/media_gallery.dart';
import 'package:semesta/src/components/info/data_builder.dart';
import 'package:semesta/src/components/info/data_helper.dart';
import 'package:semesta/src/components/layout/sameple_header.dart';
import 'package:semesta/src/widgets/extra/animated_avatar.dart';
import 'package:semesta/src/widgets/extra/direction_x.dart';
import 'package:semesta/src/widgets/extra/direction_y.dart';

class QuotedContext extends StatelessWidget {
  final Feed _content;
  final ValueChanged<String>? onLink;
  final double start, end;
  const QuotedContext(
    this._content, {
    super.key,
    this.onLink,
    this.start = 56,
    this.end = 12,
  });

  @override
  Widget build(BuildContext _) => WriterBuilder(
    _content,
    primary: false,
    (context, stats, status) => DirectionY(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      margin: EdgeInsetsDirectional.only(start: start, end: end),
      children: [
        InkWell(
          child: SamepleHeader(
            leading: AnimatedAvatar(
              MediaSource.network(status.media.url),
              size: 32,
              padding: const EdgeInsets.only(top: 6.0),
            ),
            children: [
              DirectionX(
                children: [
                  DisplayName(status.name),
                  const SizedBox(width: 4),

                  // Username(status!.uname, maxChars: 32),
                  // SizedBox(width: 4),
                  Status(created: stats.createdAt, hasIcon: false),
                ],
              ),

              if (stats.title.isNotEmpty)
                TextExpandable(stats.title, onLink: onLink),
            ],
          ),
          onTap: () => context.openById(routes.detail, stats.id),
        ),

        if (stats.media.isNotEmpty) ...[
          const SizedBox(height: 8),
          MediaGallery(
            stats.media,
            id: stats.id,
            start: 0,
            end: 0,
            ratio: 1.2,
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(12)),
          ),
        ],
      ],
    ),
  );
}
