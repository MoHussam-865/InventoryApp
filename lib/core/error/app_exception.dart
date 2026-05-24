/// Structured exception hierarchy for the app.
///
/// All repository and service methods must throw (or re-throw) one of these
/// subtypes instead of raw exceptions.  ViewModels catch them and map to
/// UI-friendly error states via [AsyncValue.error] or a Result wrapper.
sealed class AppException implements Exception {
  const AppException(this.code, this.message);

  /// Stable localization/error key used by presentation layers.
  final String code;

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// Thrown when a Drift / SQLite operation fails.
final class DatabaseException extends AppException {
  const DatabaseException([String message = 'A database error occurred.'])
    : super('errorDatabase', message);
}

/// Thrown when user-supplied data fails a business-rule validation.
final class ValidationException extends AppException {
  const ValidationException({required String code, required String message})
    : super(code, message);
}

/// Thrown when a queried record cannot be found.
final class NotFoundException extends AppException {
  const NotFoundException([
    String message = 'The requested record was not found.',
  ]) : super('errorNotFound', message);
}

/// Thrown when checkout is attempted and stock cannot cover the request.
final class InsufficientStockException extends AppException {
  const InsufficientStockException(String message)
    : super('errorInsufficientStock', message);
}
