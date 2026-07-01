import 'package:equatable/equatable.dart';
import 'package:huex/core/errors/failures.dart';
import 'package:huex/features/palette/data/models/palette_model.dart';

/// All states emitted by [PaletteBloc].
abstract class PaletteState extends Equatable {
  const PaletteState();

  @override
  List<Object?> get props => [];
}

/// Initial state before any palette data is loaded.
class PaletteInitial extends PaletteState {
  const PaletteInitial();
}

/// Shown while Hive read/write is in progress.
class PaletteLoading extends PaletteState {
  const PaletteLoading();
}

/// Emitted after history is successfully loaded from Hive.
class HistoryLoaded extends PaletteState {
  const HistoryLoaded(this.palettes);

  final List<PaletteModel> palettes;

  @override
  List<Object?> get props => [palettes];
}

/// Emitted after a palette is successfully saved to Hive.
class PaletteSaved extends PaletteState {
  const PaletteSaved(this.palette);

  final PaletteModel palette;

  @override
  List<Object?> get props => [palette];
}

/// Emitted after a palette is successfully deleted from Hive.
class PaletteDeleted extends PaletteState {
  const PaletteDeleted(this.deletedId);

  final String deletedId;

  @override
  List<Object?> get props => [deletedId];
}

/// Emitted when any Hive operation fails.
class PaletteError extends PaletteState {
  const PaletteError(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
