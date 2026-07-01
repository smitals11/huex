import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:huex/core/errors/failures.dart';

/// All states emitted by [PickerBloc].
abstract class PickerState extends Equatable {
  const PickerState();

  @override
  List<Object?> get props => [];
}

/// Initial state — home screen showing camera + gallery buttons.
class PickerInitial extends PickerState {
  const PickerInitial();
}

/// Shown while image is being picked or colors are being extracted.
class PickerLoading extends PickerState {
  const PickerLoading();
}

/// Emitted when colors have been successfully extracted from the image.
/// UI should navigate to PaletteScreen when this state is received.
class ColorsExtracted extends PickerState {
  const ColorsExtracted({
    required this.imagePath,
    required this.colors,
  });

  final String imagePath;
  final List<Color> colors;

  @override
  List<Object?> get props => [imagePath, colors];
}

/// Emitted when any error occurs — permission denied, extraction failed etc.
class PickerError extends PickerState {
  const PickerError(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
