import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:semesta/app/controllers/highlight_controller.dart';
import 'package:semesta/app/models/feed.dart';
import 'package:semesta/public/extensions/context_extension.dart';
import 'package:semesta/public/extensions/controller_extension.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/public/helpers/params_helper.dart';
import 'package:semesta/public/utils/type_def.dart';
import 'package:semesta/src/components/info/data_builder.dart';
import 'package:semesta/src/components/layout/_page.dart';
import 'package:semesta/src/components/layout/top_bar.dart';
import 'package:semesta/src/components/layout/overlapping.dart';
import 'package:semesta/src/widgets/main/option_button.dart';
import 'package:semesta/src/widgets/extra/animated_avatar.dart';
import 'package:semesta/src/widgets/extra/break_section.dart';
import 'package:semesta/src/widgets/extra/animated_button.dart';
import 'package:semesta/src/widgets/extra/direction_x.dart';
import 'package:semesta/src/widgets/extra/direction_y.dart';

class EditPostPage extends StatefulWidget {
  final String _pid;
  const EditPostPage(this._pid, {super.key});

  @override
  State<EditPostPage> createState() => _EditPostPageState();
}

class _EditPostPageState extends State<EditPostPage> {
  late Feed _content;
  late Visible _option;
  late VisibleToPost _visible;
  late final HighlightController _input;

  @override
  void initState() {
    _initPost();
    super.initState();
  }

  AsWait _initPost() async {
    final post = await pctrl.loadFeed(widget._pid);
    if (post != null) {
      _content = post;
      _option = post.visible;
      _visible = VisibleToPost.render(_option);
      _input = HighlightController(text: post.title);
    } else {
      _option = Visible.everyone;
      _input = HighlightController();
      _visible = VisibleToPost.public();
    }

    pctrl.message.value = _input.text;
  }

  @override
  Widget build(BuildContext _) => Obx(() {
    final loading = pctrl.isLoading.value;
    final hasText = pctrl.message.value.isNotEmpty;

    return WriterBuilder(
      _content,
      (context, post, user) => Overlapping(
        loading: loading,
        child: PageLayout(
          header: TopBar(
            middle: const Text('Edit post'),
            end: Padding(
              padding: const EdgeInsets.only(right: 12),
              child: AnimatedButton(
                label: loading ? 'Saving…' : 'Save',
                bgColor: hasText ? Colors.green : Colors.blueGrey,
                textColor: context.scaffold,
                onPressed: hasText
                    ? () async {
                        final updated = post.copyWith(
                          edited: true,
                          visible: _option,
                          title: _input.text.trim(),
                        );

                        await pctrl.saveChange(updated);
                        await pctrl.reloadPost();
                        if (context.mounted) context.pop();
                      }
                    : null,
              ),
            ),
          ),

          content: DirectionX(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 0),
            children: [
              AnimatedAvatar(MediaSource.network(user.media.url)),
              const SizedBox(width: 8),

              Expanded(
                child: TextField(
                  controller: _input,
                  autofocus: true,
                  maxLines: null,
                  decoration: const InputDecoration(
                    hintText: "What's new?",
                    border: InputBorder.none,
                    isCollapsed: true,
                  ),
                  style: const TextStyle(fontSize: 16, height: 1.4),
                  onChanged: (v) => pctrl.message.value = v,
                ),
              ),
            ],
          ),

          footer: DirectionY(
            size: MainAxisSize.min,
            children: [
              const BreakSection(),

              OptionButton(
                '${_visible.label} can reply',
                icon: _visible.icon,
                sizeIcon: 18,
                canPop: false,
                color: Colors.blueAccent,
                style: context.bm?.copyWith(color: Colors.blueAccent[100]),
                onTap: () => context.openVisible(_option, (opt) {
                  setState(() {
                    _option = opt;
                    _visible = VisibleToPost.render(_option);
                  });
                }),
              ),

              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  });

  @override
  void dispose() {
    _input.dispose();
    pctrl.message.value = '';
    super.dispose();
  }
}
