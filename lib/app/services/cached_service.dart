import 'dart:io';
import 'dart:math';
import 'dart:ui';
import 'package:croppy/croppy.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:semesta/public/extensions/file_extension.dart';
import 'package:semesta/public/extensions/string_extension.dart';
import 'package:semesta/public/functions/func_helper.dart';
import 'package:semesta/public/helpers/class_helper.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/public/utils/type_def.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import 'package:wechat_assets_picker/wechat_assets_picker.dart';

typedef Filer = Rxn<File>;

enum PickMedia { camera, gallery }

abstract mixin class ICachedService {
  final dio = Dio();
  final rand = Random();
  final _cache = nilJ<Filer>();
  final assets = <AssetEntity>[].obs;

  CancelToken? _cancelToken;
  Filer cacheFor(String key) {
    return _cache.putIfAbsent(key, () => Filer());
  }

  void clearFor(String key) {
    final cache = cacheFor(key);

    cache.value = null;
    cache.refresh();
  }

  String getRandom(AsList items) {
    if (items.isEmpty) return 'unknown';
    return items[rand.nextInt(items.length)];
  }

  Waits<LocationSuggestion> fetchPlaces(String input) async {
    _cancelToken?.cancel();
    _cancelToken = CancelToken();

    // cities
    final res = await dio.get(
      http,
      cancelToken: _cancelToken,
      queryParameters: {'input': input, 'types': '(cities)', 'key': api},
    );

    final sf = 'structured_formatting';
    return (res.data['predictions'] as List)
        .map(
          (p) => LocationSuggestion(
            p[sf]['main_text'],
            p[sf]['secondary_text'] ?? '',
            placeId: p['place_id'],
          ),
        )
        .cast<LocationSuggestion>()
        .toList();
  }

  AsWait getFile(String url, Defox<int, int, void>? onProgress) async {
    // Download
    final res = await dio.get(
      url,
      onReceiveProgress: onProgress,
      options: Options(responseType: ResponseType.bytes, followRedirects: true),
    );

    // Save to gallery
    final state = await ImageGallerySaverPlus.saveImage(
      Uint8List.fromList(res.data),
      quality: 100,
      isReturnImagePathOfIOS: true,
      name: url.contains('.mp4') ? 'VIDEO'.toName : 'IMAGE'.toName,
    );

    // Feedback
    if (state["isSuccess"] == false) throw StateError('Failed to save image');
  }

  AsWait imagedCropper(
    BuildContext context,
    File value, {
    ValueChanged<File>? onCropped,
    int width = 240,
    int height = 240,
  }) => showAdaptiveImageCropper(
    context,
    imageProvider: FileImage(value),
    allowedAspectRatios: [CropAspectRatio(width: width, height: height)],
    postProcessFn: (result) async {
      final file = await _formatedFile(result, value.getName);
      onCropped?.call(file);

      return result;
    },
  );

  Wait<File?> genThumbnail(File file) => handler(() async {
    final dir = await getTemporaryDirectory();
    final path = await VideoThumbnail.thumbnailFile(
      video: file.path,
      thumbnailPath: dir.path,
      imageFormat: ImageFormat.JPEG,
      maxWidth: 720, // keep reasonable
      quality: 75,
      timeMs: 1000, // ⏱️ 1s into the video
    );

    return path != null ? File(path) : null;
  }, message: 'Failed to ganerate thumbnail');

  bool unique(List<AssetEntity> from, List<AssetEntity> to) {
    bool has = false;
    for (final f in from) {
      if (!to.any((t) => t.id == f.id)) {
        has = true;
      }
    }

    return has;
  }

  Wait<File> _formatedFile(CropImageResult cropped, [String? fileName]) async {
    final byte = await cropped.uiImage.toByteData(format: ImageByteFormat.png);
    if (byte == null) {
      throw Exception('Failed to convert cropped image to byte data');
    }

    final temp = await Directory.systemTemp.createTemp();
    final file = File('${temp.path}/${fileName ?? 'avatar.png'}');
    await file.writeAsBytes(byte.buffer.asUint8List());

    return file;
  }
}
