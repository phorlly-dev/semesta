import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:semesta/app/controllers/highlight_controller.dart';
import 'package:semesta/app/models/hashtag.dart';
import 'package:semesta/app/models/mention.dart';
import 'package:semesta/public/extensions/array_extension.dart';
import 'package:semesta/public/extensions/integer_extension.dart';
import 'package:semesta/public/extensions/string_extension.dart';
import 'package:semesta/public/functions/func_helper.dart';
import 'package:semesta/public/functions/logger.dart';
import 'package:semesta/public/helpers/feed_view.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/public/utils/type_def.dart';

abstract mixin class IHelperService {
  final element = ''.obs;
  final loading = false.obs;
  final mentioned = false.obs;
  final hashtaged = false.obs;
  final input = HighlightController();
  final mentions = ValueNotifier(nilA<Mention>());
  final hashtags = ValueNotifier(nilA<Hashtag>());

  bool get showPanel {
    final has = element.value.isNotEmpty;
    if ((mentioned.value || hashtaged.value) || has) {
      return true;
    } else {
      return false;
    }
  }

  void onValChanged(String value) => timerDelayed(() async {
    if (_cursor < 0) return;

    final prefix = value.trigger(_cursor);
    final text = value.substring(0, _cursor);

    if (prefix == '@') {
      mentioned.value = true;
      hashtaged.value = false;

      final match = text.matchedFirst(r'@(\w*)$');
      if (match != null) {
        final groped = match.group(1)!;
        element.value = '@$groped';
        mentions.value = await uctrl.loadMentions(groped);
      }
    } else if (prefix == '#') {
      hashtaged.value = true;
      mentioned.value = false;

      final match = text.matchedFirst(r'#(\w*)$');
      if (match != null) {
        final groped = match.group(1)!;
        element.value = '#$groped';
        hashtags.value = await pctrl.loadHashtags(groped);
      }
    } else {
      hidePanel();
    }
  }, (_, _) => hidePanel());

  void onTypingChanged(String value) => timerDelayed(() async {
    mentions.value = await uctrl.loadPeople(value);
    element.value = value;
  }, (_, _) => onClose());

  void insertToken(String value) {
    final cursor = _cursor;
    final text = input.text;

    final before = text.substring(0, cursor);
    final after = text.substring(cursor);
    final match = before.matchedFirst();
    if (match == null) return;

    final start = match.start + match.group(1)!.length;
    input.value = TextEditingValue(
      text: text.replaceRange(start, cursor, '$value ') + after,
      selection: TextSelection.collapsed(offset: start + value.length + 1),
    );

    hidePanel();
  }

  void hidePanel() {
    onClose();
    hashtaged.nil();
    mentioned.nil();
    hashtags.nil();
  }

  final _debouncer = Debouncer();
  void timerDelayed(AsDef callback, AsError? failure) {
    _debouncer.run(() async {
      loading.has();
      try {
        await callback();
      } catch (e, s) {
        failure?.call(e, s);
        HandleLogger.warning('Something when wrong', stack: s, error: e);
      } finally {
        loading.nil();
      }
    });
  }

  void onClose() {
    element.nil();
    loading.nil();
    mentions.nil();
    _debouncer.dispose();
  }

  int get _cursor => input.selection.baseOffset;
}
