import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:palette_generator/palette_generator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:huex/core/constants/app_constants.dart';
import 'package:huex/core/errors/failures.dart';

/// Handles all image input and color extraction logic.
/// Called by [PickerBloc] — never directly from UI.
class ImageRepository {
  ImageRepository() : _picker = ImagePicker();

  final ImagePicker _picker;

  /// Request camera permission.
  Future<bool> requestCameraPermission() async {
    final status = await Permission.camera.request();
    return status.isGranted;
  }

  /// Request gallery permission — handles both Android 12 and below correctly.
  Future<bool> requestGalleryPermission() async {
    // Android 13+ uses READ_MEDIA_IMAGES
    // Android 12 and below uses READ_EXTERNAL_STORAGE
    // image_picker handles this internally — we just need to check
    if (Platform.isAndroid) {
      // Try photos permission first (Android 13+)
      final photos = await Permission.photos.request();
      if (photos.isGranted) return true;

      // Fallback for Android 12 and below
      final storage = await Permission.storage.request();
      if (storage.isGranted) return true;

      // Some Android versions grant limited access
      if (photos.isLimited) return true;

      return false;
    }

    // iOS
    final status = await Permission.photos.request();
    return status.isGranted || status.isLimited;
  }

  /// Pick an image from the device camera.
  /// Returns the file path or null if cancelled.
  Future<String?> pickFromCamera() async {
    final granted = await requestCameraPermission();
    if (!granted) throw const PermissionFailure();

    try {
      final xFile = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1920,
      );
      return xFile?.path;
    } catch (e) {
      throw const ImageFailure();
    }
  }

  /// Pick an image from the device gallery.
  /// Returns the file path or null if cancelled.
  /// Note: On Android, image_picker may work without explicit permission
  /// on newer versions — we handle both cases gracefully.
  Future<String?> pickFromGallery() async {
    try {
      // Try picking directly first — image_picker handles permissions
      // internally on Android 13+ via photo picker
      final xFile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1920,
      );
      return xFile?.path;
    } catch (e) {
      // If direct pick fails, request permission explicitly and retry
      final granted = await requestGalleryPermission();
      if (!granted) throw const PermissionFailure();

      try {
        final xFile = await _picker.pickImage(
          source: ImageSource.gallery,
          imageQuality: 85,
        );
        return xFile?.path;
      } catch (_) {
        throw const ImageFailure();
      }
    }
  }

  /// Extract dominant colors from an image file.
  /// Resizes image first for performance.
  Future<List<Color>> extractColors(String imagePath) async {
    try {
      final resizedPath = await _resizeImage(imagePath);

      final imageProvider = FileImage(File(resizedPath));
      final generator = await PaletteGenerator.fromImageProvider(
        imageProvider,
        maximumColorCount: AppConstants.maxColorsPerPalette,
      );

      final colors =
          generator.colors.take(AppConstants.maxColorsPerPalette).toList();

      if (colors.isEmpty) throw const ExtractionFailure();

      return colors;
    } on ExtractionFailure {
      rethrow;
    } catch (_) {
      throw const ExtractionFailure();
    }
  }

  /// Resize image before extraction for performance.
  Future<String> _resizeImage(String imagePath) async {
    try {
      final bytes = await File(imagePath).readAsBytes();
      final original = img.decodeImage(bytes);
      if (original == null) return imagePath;

      if (original.width <= AppConstants.imageResizeWidth &&
          original.height <= AppConstants.imageResizeHeight) {
        return imagePath;
      }

      final resized = img.copyResize(
        original,
        width: AppConstants.imageResizeWidth,
        height: AppConstants.imageResizeHeight,
      );

      final dir = Directory.systemTemp;
      final resizedPath =
          '${dir.path}/huex_temp_${DateTime.now().millisecondsSinceEpoch}.jpg';
      await File(resizedPath)
          .writeAsBytes(img.encodeJpg(resized, quality: 85));

      return resizedPath;
    } catch (_) {
      return imagePath;
    }
  }
}
