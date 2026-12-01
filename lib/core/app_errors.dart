/// Excepción base de dominio para comunicar errores comprensibles sin estados parciales.
abstract class AppException implements Exception {
  final String message;

  const AppException(this.message);

  @override
  String toString() => message;
}

/// Error de validación de datos de entrada antes de persistir.
///
/// Puede incluir errores específicos por campo para conservar la captura del usuario
/// e indicarle exactamente qué debe corregir.
class ValidationException extends AppException {
  final Map<String, String> fieldErrors;

  const ValidationException(
    super.message, {
    this.fieldErrors = const <String, String>{},
  });
}

/// Error cuando una entidad solicitada no existe.
class NotFoundException extends AppException {
  const NotFoundException(super.message);
}

/// Error de autorización cuando un usuario carece de permisos para la operación.
class AccessDeniedException extends AppException {
  const AccessDeniedException(super.message);
}

/// Error cuando se incumple una regla de negocio del dominio.
class BusinessRuleException extends AppException {
  const BusinessRuleException(super.message);
}

/// Error del proveedor de almacenamiento persistente.
class StorageException extends AppException {
  const StorageException(super.message);
}
