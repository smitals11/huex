import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:huex/core/errors/failures.dart';
import 'package:huex/features/palette/data/palette_repository.dart';
import 'package:huex/features/palette/presentation/bloc/palette_event.dart';
import 'package:huex/features/palette/presentation/bloc/palette_state.dart';

/// Manages all state for palette saving, loading, and deletion.
///
/// Events:
///   [LoadHistory]   → fetch all palettes from Hive → emit [HistoryLoaded]
///   [SavePalette]   → write palette to Hive → emit [PaletteSaved]
///   [DeletePalette] → delete from Hive → emit [PaletteDeleted]
class PaletteBloc extends Bloc<PaletteEvent, PaletteState> {
  PaletteBloc({required PaletteRepository paletteRepository})
      : _paletteRepository = paletteRepository,
        super(const PaletteInitial()) {
    on<LoadHistory>(_onLoadHistory);
    on<SavePalette>(_onSavePalette);
    on<DeletePalette>(_onDeletePalette);
  }

  final PaletteRepository _paletteRepository;

  /// Load all palettes from Hive.
  Future<void> _onLoadHistory(
    LoadHistory event,
    Emitter<PaletteState> emit,
  ) async {
    emit(const PaletteLoading());
    try {
      final palettes = await _paletteRepository.getAllPalettes();
      emit(HistoryLoaded(palettes));
    } on StorageFailure catch (e) {
      emit(PaletteError(e));
    } catch (_) {
      emit(const PaletteError(UnknownFailure()));
    }
  }

  /// Save a palette to Hive.
  Future<void> _onSavePalette(
    SavePalette event,
    Emitter<PaletteState> emit,
  ) async {
    try {
      await _paletteRepository.savePalette(event.palette);
      emit(PaletteSaved(event.palette));
      // Reload history so home screen recent list updates
      add(const LoadHistory());
    } on StorageFailure catch (e) {
      emit(PaletteError(e));
    } catch (_) {
      emit(const PaletteError(UnknownFailure()));
    }
  }

  /// Delete a palette from Hive.
  Future<void> _onDeletePalette(
    DeletePalette event,
    Emitter<PaletteState> emit,
  ) async {
    try {
      await _paletteRepository.deletePalette(event.paletteId);
      emit(PaletteDeleted(event.paletteId));
      // Reload history after deletion
      add(const LoadHistory());
    } on StorageFailure catch (e) {
      emit(PaletteError(e));
    } catch (_) {
      emit(const PaletteError(UnknownFailure()));
    }
  }
}
