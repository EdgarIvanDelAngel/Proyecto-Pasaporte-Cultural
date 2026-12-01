import '../../core/app_errors.dart';
import '../models/user_model.dart';

/// Servicio de autorización que garantiza las reglas 8 y 9 en capa de operaciones.
///
/// Impide que un visitante ejecute operaciones de escritura de editor aunque intente
/// invocar el servicio directamente sin pasar por la interfaz.
class AuthorizationService {
  const AuthorizationService();

  /// Verifica que exista un usuario autenticado.
  UserModel requireAuthenticated(UserModel? user) {
    if (user == null) {
      throw const AccessDeniedException(
        'Debes iniciar sesión para realizar esta operación.',
      );
    }
    return user;
  }

  /// Verifica que el usuario autenticado tenga rol `editor`.
  UserModel requireEditor(UserModel? user) {
    final authenticated = requireAuthenticated(user);
    if (!authenticated.isEditor) {
      throw const AccessDeniedException(
        'Acceso denegado: esta operación es exclusiva del perfil Editor.',
      );
    }
    return authenticated;
  }

  /// Verifica que el usuario solo acceda o modifique recursos propios (salvo editor si aplica).
  void requireSelfAccess(UserModel? actor, String ownerUserId) {
    final authenticated = requireAuthenticated(actor);
    if (authenticated.id != ownerUserId.trim()) {
      throw const AccessDeniedException(
        'No tienes permiso para consultar o modificar datos de otro usuario.',
      );
    }
  }
}
