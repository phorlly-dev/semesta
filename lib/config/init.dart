import 'dart:async';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:semesta/public/bindings/global_bindings.dart';
import 'package:semesta/config/app_start.dart';
import 'package:semesta/public/functions/logger.dart';
import 'package:semesta/app/services/firebase_service.dart';
import 'package:semesta/public/functions/search_manager.dart';
import 'package:semesta/public/utils/type_def.dart';
import 'package:wechat_assets_picker/wechat_assets_picker.dart';

class AppInitialize {
  const AppInitialize._();

  static void load() {
    BindingBase.debugZoneErrorsAreFatal = true;

    runZonedGuarded(
      () async {
        // Must be FIRST inside the zone:
        WidgetsFlutterBinding.ensureInitialized();

        /// Initialize Hive and open necessary boxes before running the app.
        await _cachedStorage();

        /// Register the asset picker observer to listen for changes in the asset library.
        AssetPicker.registerObserve();

        // Enables logging with the photo_manager.
        await PhotoManager.setLog(true);

        //Service
        await FirebaseService().init();

        // Register GetX controllers, etc.
        GlobalBindings().dependencies();

        //ScreenUtil
        await ScreenUtil.ensureScreenSize();

        //The error handler early
        _onError();

        //Run app
        return runApp(const AppStart());
      },
      (error, stack) async {
        await FirebaseCrashlytics.instance.recordError(
          error,
          stack,
          printDetails: true,
        );
      },
    );
  }

  static void _onError() {
    FlutterError.onError = (details) {
      FlutterError.presentError(details);
      HandleLogger.error('Something went wrong.!', error: details.exception);
      HandleLogger.track('Info logged', stack: details.stack);
    };
  }

  static AsWait _cachedStorage() async {
    await Hive.initFlutter();
    await Hive.openBox<String>('settings');
    final box = await Hive.openBox<List>('searches');
    Get.put(SearchManager(box));
  }
}
