import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:semesta/public/utils/type_def.dart';

class DirectionController extends GetxController {
  final index = 0.obs;
  final current = 0.obs;
  final visible = true.obs;

  final Mapper<GlobalKey> _cache = {};
  GlobalKey<State<StatefulWidget>> stateFor(String key) {
    return _cache.putIfAbsent(key, () => GlobalKey());
  }

  void clearFor(String key) => _cache.remove(key);

  void letsgo(String key) async {
    final ctx = stateFor(key).currentContext;
    if (ctx == null) return;

    await Scrollable.ensureVisible(ctx, duration: Durations.long4);
  }

  // @override
  // void onInit() {
  //   ever(index, (index) => _attachListener(index));
  //   _attachListener(0); // default

  //   super.onInit();
  // }

  // final controllers = List.generate(3, (_) => ScrollController());

  // void jump() => controllers[index.value].animateTo(
  //   0,
  //   duration: Durations.extralong4,
  //   curve: Curves.easeOut,
  // );

  // void _attachListener(int index) {
  //   for (final ctrl in controllers) {
  //     ctrl.removeListener(_listener);
  //   }
  //   controllers[index].addListener(_listener);
  //   update();
  // }

  // void _listener() {
  //   final ctrl = controllers[index.value];
  //   if (!ctrl.hasClients) return;

  //   final direction = ctrl.position.userScrollDirection;
  //   if (direction == ScrollDirection.reverse) {
  //     visible.value = false;
  //   } else if (direction == ScrollDirection.forward) {
  //     visible.value = true;
  //   }
  // }

  // @override
  // void onClose() {
  //   for (final ctrl in controllers) {
  //     ctrl.dispose();
  //   }
  //   super.onClose();
  // }
}
