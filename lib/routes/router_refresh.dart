import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:semesta/public/helpers/feed_view.dart';
import 'package:semesta/public/utils/type_def.dart';

class RouterRefresh extends ChangeNotifier {
  final ValueNotifier<bool> _ready;
  late final VoidCallback _readyListener;
  late final StreamSubscription<User?> _authSub;

  RouterRefresh(Sync<User?> auth, ValueNotifier<bool> ready) : _ready = ready {
    _authSub = auth.asBroadcastStream().listen((_) => notifyListeners());
    _readyListener = () => notifyListeners();
    _ready.addListener(_readyListener);
  }

  @override
  void dispose() {
    _authSub.cancel();
    _ready.removeListener(_readyListener);
    super.dispose();
  }
}

Sync<T> debounce<T>(Sync<T> source, Duration delay) {
  StreamController<T>? controller;

  final db = Debouncer(delay);
  controller = StreamController<T>(
    sync: true,
    onListen: () => source.listen(
      (event) => db.run(() => controller?.add(event)),
      onError: controller?.addError,
      onDone: controller?.close,
    ),
  );

  return controller.stream;
}
