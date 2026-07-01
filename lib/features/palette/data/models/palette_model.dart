import 'package:hive/hive.dart';

part 'palette_model.g.dart';

/// Represents a saved color palette in local storage.
/// @HiveType marks this class for Hive code generation.
/// Run: flutter pub run build_runner build --delete-conflicting-outputs
@HiveType(typeId: 0)
class PaletteModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)

  /// Colors stored as ARGB int values (Color.value)
  final List<int> colorValues;

  @HiveField(2)

  /// Absolute path to the source image on device
  final String imagePath;

  @HiveField(3)
  final DateTime createdAt;

  PaletteModel({
    required this.id,
    required this.colorValues,
    required this.imagePath,
    required this.createdAt,
  });

  @override
  String toString() => 'PaletteModel(id: $id, colors: ${colorValues.length}, createdAt: $createdAt)';
}
