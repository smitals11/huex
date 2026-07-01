/// Base class for all app-level failures.
/// Use these instead of raw exceptions for cleaner error handling in BLoC.
abstract class Failure {
  final String message;
  const Failure(this.message);
}

/// Thrown when camera or gallery permission is denied
class PermissionFailure extends Failure {
  const PermissionFailure() : super('Permission denied. Please enable in Settings.');
}

/// Thrown when image cannot be read or decoded
class ImageFailure extends Failure {
  const ImageFailure() : super('Could not read image. Please try another.');
}

/// Thrown when palette_generator returns no colors
class ExtractionFailure extends Failure {
  const ExtractionFailure() : super('Could not extract colors. Try a different image.');
}

/// Thrown when Hive read/write fails
class StorageFailure extends Failure {
  const StorageFailure([String message = 'Storage error. Please try again.'])
      : super(message);
}

/// Thrown for unexpected/unknown errors
class UnknownFailure extends Failure {
  const UnknownFailure() : super('Something went wrong. Please try again.');
}
