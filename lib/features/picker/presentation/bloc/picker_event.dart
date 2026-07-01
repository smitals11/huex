import 'package:equatable/equatable.dart';

/// All events that can be dispatched to [PickerBloc].
abstract class PickerEvent extends Equatable {
  const PickerEvent();

  @override
  List<Object?> get props => [];
}

/// Dispatched when user taps the Camera button.
class PickImageFromCamera extends PickerEvent {
  const PickImageFromCamera();
}

/// Dispatched when user taps the Gallery button.
class PickImageFromGallery extends PickerEvent {
  const PickImageFromGallery();
}

/// Dispatched internally after image is selected — triggers color extraction.
class ExtractColorsFromImage extends PickerEvent {
  const ExtractColorsFromImage(this.imagePath);

  final String imagePath;

  @override
  List<Object?> get props => [imagePath];
}

/// Dispatched when user cancels picker or dismisses an error.
class ResetPicker extends PickerEvent {
  const ResetPicker();
}
