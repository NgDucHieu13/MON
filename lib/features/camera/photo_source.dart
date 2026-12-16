import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:app_settings/app_settings.dart';
import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:image_picker/image_picker.dart' show ImagePicker, ImageSource;

enum PhotoIssue implements Exception {
  denied,
  restricted,
  unavailable,
  camera,
  capture,
  flash,
  gallery,
  galleryDenied,
  invalid,
  tooLarge,
  settings,
}

class PhotoDraft {
  const PhotoDraft(this.bytes, {required this.fromGallery});
  final Uint8List bytes;
  final bool fromGallery;
}

class LensInfo {
  const LensInfo({
    required this.front,
    required this.canSwitch,
    required this.canFlash,
  });
  final bool front;
  final bool canSwitch;
  final bool canFlash;
}

abstract interface class PhotoSource {
  Future<LensInfo> open({required bool front});
  Widget preview();
  Future<void> flash(bool enabled);
  Future<PhotoDraft> capture();
  Future<PhotoDraft?> pick();
  Future<void> settings();
  Future<void> release();
}

// Decode one frame and export its pixels only. No file paths or EXIF in the draft.
Future<PhotoDraft> preparePhoto(XFile file, {required bool fromGallery}) async {
  const maxBytes = 24 * 1024 * 1024;
  if (await file.length() > maxBytes) throw PhotoIssue.tooLarge;
  final bytes = await file.readAsBytes();
  if (bytes.isEmpty) throw PhotoIssue.invalid;
  if (bytes.length > maxBytes) throw PhotoIssue.tooLarge;
  try {
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    try {
      final descriptor = await ui.ImageDescriptor.encoded(buffer);
      try {
        final width = descriptor.width;
        final height = descriptor.height;
        if (width * height > 64000000) throw PhotoIssue.tooLarge;
        final ratio = math.min(1.0, 1920 / math.max(width, height));
        final codec = await descriptor.instantiateCodec(
          targetWidth: math.max(1, (width * ratio).round()),
          targetHeight: math.max(1, (height * ratio).round()),
        );
        try {
          final frame = await codec.getNextFrame();
          try {
            final data = await frame.image.toByteData(
              format: ui.ImageByteFormat.png,
            );
            if (data == null) throw PhotoIssue.invalid;
            return PhotoDraft(
              data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
              fromGallery: fromGallery,
            );
          } finally {
            frame.image.dispose();
          }
        } finally {
          codec.dispose();
        }
      } finally {
        descriptor.dispose();
      }
    } finally {
      buffer.dispose();
    }
  } on PhotoIssue {
    rethrow;
  } catch (_) {
    throw PhotoIssue.invalid;
  }
}

class NativePhotoSource implements PhotoSource {
  CameraController? _controller;

  @override
  Future<LensInfo> open({required bool front}) async {
    try {
      if (!Platform.isAndroid && !Platform.isIOS) throw PhotoIssue.unavailable;
      final cameras = await availableCameras().timeout(
        const Duration(seconds: 12),
      );
      if (cameras.isEmpty) throw PhotoIssue.unavailable;
      final back = cameras
          .where((c) => c.lensDirection == CameraLensDirection.back)
          .firstOrNull;
      final selfie = cameras
          .where((c) => c.lensDirection == CameraLensDirection.front)
          .firstOrNull;
      final lens = (front ? selfie : back) ?? back ?? selfie ?? cameras.first;
      final controller = CameraController(
        lens,
        ResolutionPreset.veryHigh,
        enableAudio: false,
      );
      _controller = controller;
      await controller.initialize();
      var canFlash = lens.lensDirection == CameraLensDirection.back;
      try {
        await controller.setFlashMode(FlashMode.off);
      } on CameraException {
        canFlash = false;
      }
      return LensInfo(
        front: lens == selfie,
        canSwitch: back != null && selfie != null,
        canFlash: canFlash,
      );
    } on CameraException catch (e) {
      throw switch (e.code) {
        'CameraAccessDenied' ||
        'CameraAccessDeniedWithoutPrompt' => PhotoIssue.denied,
        'CameraAccessRestricted' => PhotoIssue.restricted,
        _ => PhotoIssue.camera,
      };
    } on MissingPluginException {
      throw PhotoIssue.unavailable;
    }
  }

  @override
  Widget preview() => LayoutBuilder(
    builder: (context, box) {
      final lens = _controller!;
      final raw = lens.value.aspectRatio;
      final portrait =
          MediaQuery.orientationOf(context) == Orientation.portrait;
      final ratio = portrait ? 1 / raw : raw;
      return ClipRect(
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: box.maxHeight * ratio,
            height: box.maxHeight,
            child: CameraPreview(lens),
          ),
        ),
      );
    },
  );

  @override
  Future<void> flash(bool enabled) =>
      _controller!.setFlashMode(enabled ? FlashMode.always : FlashMode.off);

  @override
  Future<PhotoDraft> capture() async {
    final file = await _controller!.takePicture();
    try {
      return await preparePhoto(file, fromGallery: false);
    } finally {
      // Only remove this plugin's camera output. Never delete gallery files.
      try {
        await File(file.path).delete();
      } on FileSystemException {
        // The OS may already have cleared its temporary directory.
      }
    }
  }

  @override
  Future<PhotoDraft?> pick() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        requestFullMetadata: false,
      );
      if (picked == null) return null;
      return await preparePhoto(picked, fromGallery: true);
    } on PlatformException catch (e) {
      if (e.code == 'photo_access_denied' ||
          e.code == 'photo_access_restricted') {
        throw PhotoIssue.galleryDenied;
      }
      rethrow;
    }
  }

  @override
  Future<void> settings() => AppSettings.openAppSettings();

  @override
  Future<void> release() async {
    final controller = _controller;
    _controller = null;
    await controller?.dispose();
  }
}
