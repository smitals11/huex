import 'package:equatable/equatable.dart';
import 'package:huex/features/palette/data/models/palette_model.dart';

/// All events that can be dispatched to [PaletteBloc].
abstract class PaletteEvent extends Equatable {
  const PaletteEvent();

  @override
  List<Object?> get props => [];
}

/// Load all saved palettes from Hive — dispatched when History screen opens.
class LoadHistory extends PaletteEvent {
  const LoadHistory();
}

/// Save a palette to Hive — dispatched when Save button tapped on PaletteScreen.
class SavePalette extends PaletteEvent {
  const SavePalette(this.palette);

  final PaletteModel palette;

  @override
  List<Object?> get props => [palette];
}

/// Delete a palette from Hive — dispatched after delete confirmation.
class DeletePalette extends PaletteEvent {
  const DeletePalette(this.paletteId);

  final String paletteId;

  @override
  List<Object?> get props => [paletteId];
}
