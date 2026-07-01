import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:huex/core/errors/failures.dart';
import 'package:huex/features/picker/data/image_repository.dart';
import 'package:huex/features/picker/presentation/bloc/picker_event.dart';
import 'package:huex/features/picker/presentation/bloc/picker_state.dart';

/// Manages all state for the image picking and color extraction flow.
///
/// Events:
///   [PickImageFromCamera] → request permission → pick image → extract colors
///   [PickImageFromGallery] → request permission → pick image → extract colors
///   [ExtractColorsFromImage] → run palette_generator → emit [ColorsExtracted]
///   [ResetPicker] → return to [PickerInitial]
class PickerBloc extends Bloc<PickerEvent, PickerState> {
  PickerBloc({required ImageRepository imageRepository})
      : _imageRepository = imageRepository,
        super(const PickerInitial()) {
    on<PickImageFromCamera>(_onPickFromCamera);
    on<PickImageFromGallery>(_onPickFromGallery);
    on<ExtractColorsFromImage>(_onExtractColors);
    on<ResetPicker>(_onReset);
  }

  final ImageRepository _imageRepository;

  /// Handle camera pick event.
  Future<void> _onPickFromCamera(
    PickImageFromCamera event,
    Emitter<PickerState> emit,
  ) async {
    emit(const PickerLoading());
    try {
      final path = await _imageRepository.pickFromCamera();
      if (path == null) {
        // User cancelled — reset without showing error
        emit(const PickerInitial());
        return;
      }
      add(ExtractColorsFromImage(path));
    } on PermissionFailure catch (e) {
      emit(PickerError(e));
    } on ImageFailure catch (e) {
      emit(PickerError(e));
    } catch (_) {
      emit(const PickerError(UnknownFailure()));
    }
  }

  /// Handle gallery pick event.
  Future<void> _onPickFromGallery(
    PickImageFromGallery event,
    Emitter<PickerState> emit,
  ) async {
    emit(const PickerLoading());
    try {
      final path = await _imageRepository.pickFromGallery();
      if (path == null) {
        // User cancelled — reset without showing error
        emit(const PickerInitial());
        return;
      }
      add(ExtractColorsFromImage(path));
    } on PermissionFailure catch (e) {
      emit(PickerError(e));
    } on ImageFailure catch (e) {
      emit(PickerError(e));
    } catch (_) {
      emit(const PickerError(UnknownFailure()));
    }
  }

  /// Handle color extraction from selected image.
  Future<void> _onExtractColors(
    ExtractColorsFromImage event,
    Emitter<PickerState> emit,
  ) async {
    emit(const PickerLoading());
    try {
      final colors = await _imageRepository.extractColors(event.imagePath);
      emit(ColorsExtracted(
        imagePath: event.imagePath,
        colors: colors,
      ));
    } on ExtractionFailure catch (e) {
      emit(PickerError(e));
    } catch (_) {
      emit(const PickerError(UnknownFailure()));
    }
  }

  /// Reset back to initial state.
  void _onReset(ResetPicker event, Emitter<PickerState> emit) {
    emit(const PickerInitial());
  }
}
