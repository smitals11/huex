import 'package:hive_flutter/hive_flutter.dart';
import 'package:huex/core/constants/app_constants.dart';
import 'package:huex/core/errors/failures.dart';
import 'package:huex/features/palette/data/models/palette_model.dart';

/// Handles all Hive read/write operations for palettes.
/// Called by [PaletteBloc] — never directly from UI.
class PaletteRepository {

  Box<PaletteModel> get _box =>
      Hive.box<PaletteModel>(AppConstants.paletteBoxName);

  /// Returns all saved palettes sorted newest first.
  /// Throws [StorageFailure] if Hive read fails.
  Future<List<PaletteModel>> getAllPalettes() async {
    try {
      final palettes = _box.values.toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return palettes;
    } catch (_) {
      throw const StorageFailure('Could not load palettes.');
    }
  }

  /// Save a palette to Hive.
  /// Enforces [AppConstants.maxHistoryCount] limit — removes oldest if exceeded.
  /// Throws [StorageFailure] if write fails.
  Future<void> savePalette(PaletteModel palette) async {
    try {
      await _box.put(palette.id, palette);
      await _enforceHistoryLimit();
    } catch (_) {
      throw const StorageFailure('Could not save palette.');
    }
  }

  /// Delete a palette by ID.
  /// Throws [StorageFailure] if delete fails.
  Future<void> deletePalette(String id) async {
    try {
      await _box.delete(id);
    } catch (_) {
      throw const StorageFailure('Could not delete palette.');
    }
  }

  /// Remove oldest palettes if history exceeds max limit.
  Future<void> _enforceHistoryLimit() async {
    final all = _box.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    if (all.length > AppConstants.maxHistoryCount) {
      final toDelete = all.sublist(AppConstants.maxHistoryCount);
      for (final palette in toDelete) {
        await _box.delete(palette.id);
      }
    }
  }
}
