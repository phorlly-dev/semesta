import 'package:flutter/material.dart';
import 'package:semesta/app/controllers/highlight_controller.dart';
import 'package:semesta/app/models/feed.dart';
import 'package:semesta/public/extensions/context_extension.dart';
import 'package:semesta/public/extensions/date_time_extension.dart';
import 'package:semesta/public/utils/connector.dart';
import 'package:semesta/public/helpers/params_helper.dart';
import 'package:semesta/src/components/composer/post_editor.dart';
import 'package:semesta/src/components/global/text_expandable.dart';
import 'package:semesta/src/components/info/data_builder.dart';
import 'package:semesta/src/components/info/data_helper.dart';
import 'package:semesta/src/components/info/referenced_to_post.dart';
import 'package:semesta/src/components/layout/sameple_header.dart';
import 'package:semesta/src/components/layout/stacked_overlap.dart';
import 'package:semesta/src/widgets/main/imaged_render.dart';
import 'package:semesta/src/widgets/extra/animated_avatar.dart';
import 'package:semesta/src/widgets/extra/direction_x.dart';
import 'package:semesta/src/widgets/extra/direction_y.dart';
import 'package:wechat_assets_picker/wechat_assets_picker.dart';

class CommentEditor extends StatelessWidget {
  final Feed _post;
  final String avatar;
  final String? label;
  final double start, end;
  final List<AssetEntity> assets;
  final HighlightController? input;
  final ValueChanged<int>? onRemove;
  final ValueChanged<String>? onChanged;
  const CommentEditor(
    this._post, {
    super.key,
    this.label,
    this.onChanged,
    this.onRemove,
    this.avatar = '',
    this.input,
    this.assets = const [],
    this.start = 50,
    this.end = 314,
  });

  double get center => (start * .5) + 8;

  @override
  Widget build(BuildContext _) => WriterBuilder(
    _post,
    (context, parent, actor) => DirectionY(
      children: [
        StackedOverlap(
          firstChild: CustomPaint(
            painter: Connector(
              Offset(center, start),
              Offset(center, _post.media.isEmpty ? 78 : end),
              context.divider,
            ),
          ),
          nextChild: SamepleHeader(
            leading: AnimatedAvatar(
              MediaSource.network(actor.media.url),
              padding: EdgeInsets.only(top: 8),
            ),
            children: [
              DirectionX(
                children: [
                  DisplayName(actor.name),

                  // const SizedBox(width: 6),
                  // Username(actor.uname),
                  const Spacer(),
                  Text(
                    parent.createdAt.toAgo,
                    style: TextStyle(
                      color: Colors.grey.shade500,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),

              TextExpandable(parent.title, textColor: context.secondary),

              if (parent.media.isNotEmpty) ...[
                const SizedBox(height: 6),
                ImagedRender(
                  parent.media[0],
                  borderRadius: BorderRadius.circular(8),
                ),
                const SizedBox(height: 6),
              ],

              DisplayParent(actor.uname),
              const SizedBox(height: 2),
            ],
          ),
        ),

        PostEditor(
          avatar: avatar,
          input: input,
          label: label,
          onChanged: onChanged,
          assets: assets,
          onRemove: onRemove,
        ),
      ],
    ),
  );
}
