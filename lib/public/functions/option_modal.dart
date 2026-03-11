import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:semesta/app/models/feed.dart';
import 'package:semesta/public/extensions/context_extension.dart';
import 'package:semesta/public/extensions/model_extension.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/src/components/info/data_builder.dart';
import 'package:semesta/src/components/info/data_helper.dart';
import 'package:semesta/src/widgets/main/option_button.dart';

class OptionModal {
  final BuildContext _context;
  const OptionModal(this._context);

  void targetOptions(
    Feed feed, {
    String name = '',
    bool active = false,
    bool profiled = true,
  }) => _context.openSheet(
    children: [
      if (!profiled)
        OptionButton(
          'Go to profile',
          icon: Icons.person,
          onTap: () async {
            await _context.openProfile(feed.uid, false);
          },
        ),

      OptionButton(
        active ? 'Unsave' : 'Save',
        icon: active ? Icons.bookmark_remove_outlined : Icons.bookmark_border,
        onTap: () => actrl.toggleBookmark(feed),
      ),

      FollowBuilder(feed.uid, (context, _, status) {
        final iFollow = status.iFollow;
        return OptionButton(
          iFollow ? 'Unfollow @$name' : 'Follow @$name',
          icon: iFollow ? Icons.person_remove_alt_1 : Icons.person_add,
          onTap: () {
            if (iFollow) {
              context.dialog(
                icon: CombinedText(primary: 'Unfollow', secondary: '$name?'),
                children: [Text(unfollow)],
                onConfirm: () {
                  context.pop();
                  actrl.toggleFollow(feed.uid);
                },
                labelBtn: 'Unfollow',
                iconBtn: Icons.person_remove_sharp,
                color: context.onSurface,
              );
            } else {
              actrl.toggleFollow(feed.uid);
            }
          },
        );
      }),

      OptionButton(
        'Not interested',
        icon: Icons.visibility_off_outlined,
        onTap: () {},
      ),

      OptionButton(
        'Block',
        icon: Icons.person_off,
        color: _context.error,
        onTap: () {},
      ),

      OptionButton(
        'Report',
        icon: Icons.report_problem_outlined,
        color: _context.error,
        onTap: () {},
      ),
    ],
  );

  void currentOptions(
    Feed post, {
    bool active = false,
    bool profiled = false,
  }) => _context.openSheet(
    children: [
      if (profiled && post.editable)
        StreamBuilder(
          stream: post.editCountdown$,
          builder: (_, snap) {
            if (!snap.hasData || snap.data == Duration.zero) {
              return const SizedBox.shrink();
            }

            final remaining = snap.data!;
            final opacity = remaining.inSeconds <= 10 ? 0.6 : 1.0;

            return Opacity(
              opacity: opacity,
              child: OptionButton(
                'Edit post',
                icon: Icons.edit_square,
                status: Text(
                  post.formatMMSS(remaining),
                  style: _context.texts.bodyMedium?.copyWith(
                    color: _context.outline,
                  ),
                ),
                onTap: () => _context.openById(routes.change, post.id),
              ),
            );
          },
        ),

      if (!profiled)
        OptionButton(
          icon: Icons.person,
          'Go to profile',
          onTap: () async {
            await _context.openProfile(post.uid, true);
          },
        ),

      OptionButton(
        active ? 'Unsave' : 'Save',
        icon: active ? Icons.bookmark_remove_outlined : Icons.bookmark_border,
        onTap: () => actrl.toggleBookmark(post),
      ),

      if (profiled) ...[
        OptionButton(
          'Change who can reply',
          icon: 'comment.png',
          color: _context.primary,
          onTap: () {
            _context.openVisible(post.visible, (opt) async {
              await pctrl.saveChange(post.copyWith(visible: opt, edited: true));
            });
          },
        ),

        OptionButton(
          'Delete post',
          icon: Icons.delete_outline,
          color: _context.error,
          onTap: () {
            _context.dialog(
              title: Text('Delete Post?', style: _context.bl),
              children: [
                const Text(
                  "If you delete this post, you won't be able to restore it.",
                ),
              ],
              onConfirm: () async {
                _context.pop();
                await pctrl.remove(post);
              },
              color: _context.error,
            );
          },
        ),
      ],

      SizedBox(height: profiled ? 12 : 6),
    ],
  );

  void repostOptions(Feed feed, [bool active = false]) => _context.openSheet(
    children: [
      OptionButton(
        active ? 'Undo Repost' : 'Repost',
        icon: Icons.autorenew_rounded,
        onTap: () => actrl.toggleRepost(feed, active),
      ),

      OptionButton(
        'Quote',
        icon: Icons.edit_square,
        onTap: () => _context.openById(routes.repost, feed.id),
      ),
      const SizedBox(height: 12),
    ],
  );

  void shareOptions(Feed feed, [bool active = false]) => _context.openSheet(
    children: [
      Padding(
        padding: const EdgeInsets.only(left: 8, bottom: 16),
        child: Text(
          'Share post',
          style: _context.hs?.copyWith(fontWeight: FontWeight.bold),
        ),
      ),

      OptionButton(
        icon: Icons.email_outlined,
        'Send via Direct Message',
        onTap: () async {},
      ),

      OptionButton(icon: 'share.png', 'Share post via...', onTap: () {}),

      OptionButton(
        active ? 'Unsave' : 'Save',
        icon: active ? Icons.bookmark_remove_outlined : Icons.bookmark_border,
        onTap: () => actrl.toggleBookmark(feed),
      ),

      OptionButton(icon: Icons.copy_outlined, 'Copy link', onTap: () {}),

      const SizedBox(height: 12),
    ],
  );

  void mediaOptions(
    VoidCallback? onSave,
    VoidCallback? onShare,
    VoidCallback? onReport,
  ) => _context.openSheet(
    children: [
      OptionButton(
        'Save to photo',
        icon: Icons.file_download_outlined,
        onTap: onSave,
      ),

      OptionButton('Share external', icon: 'share.png', onTap: onShare),

      OptionButton(
        'Report photo',
        icon: Icons.report_outlined,
        onTap: onReport,
      ),

      const SizedBox(height: 12),
    ],
  );
}
