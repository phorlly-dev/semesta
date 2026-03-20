import 'dart:async';
import 'dart:math';
import 'dart:developer' as dev;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:semesta/public/functions/func_helper.dart';
import 'package:semesta/public/functions/logger.dart';
import 'package:semesta/app/controllers/cached_controller.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/public/utils/type_def.dart';

abstract class IController<T> extends GetxController
    with ICachedController<T>, BaseController {
  final isLoading = false.obs;
  final RxString hasError = ''.obs;
  final RxString message = ''.obs;

  /// A reusable async handler for try/catch/finally logic.
  AsWait handleAsync(
    AsDef callback, {
    AsError? failure,
    ValueChanged<bool>? onFinal,
  }) async {
    // 1. Set loading state to true *before* the operation starts.
    isLoading.value = true;
    try {
      // 2. Clear any previous error.
      hasError.value = ''; // Or an empty string, depending on your type
      message.value = '';

      // 3. Execute the function with () and await its completion.
      await callback();

      // 4. Consolidate error handling to catch all errors and exceptions.
    } catch (e, s) {
      failure?.call(e, s);
      hasError.value = e.toString();
      HandleLogger.error('Operation Failed on $T', error: e, stack: s);
    } finally {
      // 5. This now correctly runs *after* the async operation is done.
      isLoading.value = false;
      onFinal?.call(false);
    }
  }

  AsWait tryCatch(
    AsDef callback, {
    AsError? failure,
    ValueChanged<bool>? onFinal,
  }) async {
    try {
      await callback();
    } catch (e, s) {
      failure?.call(e, s);
      HandleLogger.error('Operation Failed on $T', error: e, stack: s);
    } finally {
      onFinal?.call(false);
    }
  }

  final rand = Random();
  int get sessionSeed => rand.nextInt(1 << 31);
  int get refreshSeed => sessionSeed + rand.nextInt(1000);
  String getRandomId(List<String> ids) {
    if (ids.isEmpty) return 'unknown';

    return ids[rand.nextInt(ids.length)];
  }
}

mixin BaseController on GetxController {
  final subs = nilJ<StreamSubscription<Object>>();

  /// Track a subscription
  StreamSubscription<T> track<T extends Object>(
    String key,
    StreamSubscription<T> value,
  ) {
    subs[key]?.cancel();
    subs[key] = value;

    assert(() {
      dev.log('Tracked subscription: ${subs.length}', time: now, name: 'TOKEN');
      return true;
    }());

    return value;
  }

  void syncTrack<T extends Object>(
    String key,
    Sync<T> value,
    ValueChanged<T> data,
  ) => track(key, value.listen(data));

  /// Cancel all tracked streams
  AsWait reset() async {
    for (final sub in subs.values) {
      await sub.cancel();
    }
    subs.clear();
    dev.log('All subscriptions have been reset.', time: now, name: 'TOKEN');
  }

  @override
  AsWait onClose() {
    super.onClose();
    return reset();
  }
}
