import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:palette_generator_master/palette_generator_master.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:huex/core/constants/app_constants.dart';
import 'package:huex/core/errors/failures.dart';

/// Handles all image input and color extraction logic.
/// Uses palette_generator_master (replaces discontinued palette_generator).
///
/// HOW COLOR EXTRACTION WORKS (MMCQ Algorithm):
/// 1. Image is sampled (every Nth pixel read — not all pixels)
/// 2. All sampled pixels are plotted in a 3D RGB color cube
/// 3. Cube is repeatedly cut in half at median color point
/// 4. This creates N smaller cubes (one per color you want)
/// 5. Each cube's pixels are averaged → one representative color
/// 6. Result: N most distinct dominant colors from the image
///
/// palette_generator_master improves on this by:
/// - Using LAB color space (matches human perception better than RGB)
/// - Better scoring to avoid near-duplicate colors in results
class ImageRepository {
  ImageRepository() : _picker = ImagePicker();

  final ImagePicker _picker;

  /// Request camera permission.
  Future<bool> requestCameraPermission() async {
    final status = await Permission.camera.request();
    return status.isGranted;
  }

  /// Request gallery permission — handles Android 13+ and below.
  Future<bool> requestGalleryPermission() async {
    if (Platform.isAndroid) {
      final photos = await Permission.photos.request();
      if (photos.isGranted || photos.isLimited) return true;
      final storage = await Permission.storage.request();
      return storage.isGranted;
    }
    final status = await Permission.photos.request();
    return status.isGranted || status.isLimited;
  }

  /// Pick image from camera.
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
    } catch (_) {
      throw const ImageFailure();
    }
  }

  /// Pick image from gallery.
  /// Tries direct pick first — image_picker handles permissions
  /// internally on Android 13+ via system photo picker.
  Future<String?> pickFromGallery() async {
    try {
      final xFile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1920,
      );
      return xFile?.path;
    } catch (_) {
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
  ///
  /// Uses LAB color space for more perceptually accurate results —
  /// colors that look different to human eyes will be treated as
  /// more distinct by the algorithm.
  ///
  /// Returns up to [AppConstants.maxColorsPerPalette] colors.
  Future<List<Color>> extractColors(String imagePath) async {
    try {
      final resizedPath = await _resizeImage(imagePath);
      final imageProvider = FileImage(File(resizedPath));

      // Use LAB color space — better perceptual accuracy than RGB
      // This means fewer near-duplicate colors in results
      final generator = await PaletteGeneratorMaster.fromImageProvider(
        imageProvider,
        maximumColorCount: AppConstants.maxColorsPerPalette,
        colorSpace: ColorSpace.lab,
      );

      final colors = generator.colors
          .take(AppConstants.maxColorsPerPalette)
          .toList();

      if (colors.isEmpty) throw const ExtractionFailure();

      return colors;
    } on ExtractionFailure {
      rethrow;
    } catch (_) {
      throw const ExtractionFailure();
    }
  }

  /// Resize image before extraction for performance.
  /// Large images (e.g. 12MP camera photos) slow extraction significantly.
  /// Resizing to 800x800 has negligible impact on color accuracy.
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