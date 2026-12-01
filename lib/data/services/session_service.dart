import '../../core/app_errors.dart';
import '../models/user_model.dart';
import '../repositories/session_repository.dart';
import '../repositories/user_repository.dart';

/// Servicio de gestión de acceso y sesión persistente.
class SessionService {
  final UserRepository _userRepository;
  final SessionRepository _sessionRepository;

  SessionService({
    required this._userRepository,
    required this._sessionRepository,
  });

  /// Operación obligatoria: `Sesión.usuarioActual() -> usuario o ausencia de sesión`.
  UserModel? usuarioActual() {
    final activeId = _sessionRepository.getActiveUserId();
    if (activeId == null || activeId.trim().isEmpty) {
      return null;
    }
    return _userRepository.getById(activeId);
  }

  bool get haySesionActiva => usuarioActual() != null;

  /// Devuelve la lista de perfiles disponibles para inicio de sesión de demostración.
  List<UserModel> usuariosDisponibles() => _userRepository.getAll();

  /// Inicia sesión seleccionando un perfil existente y guarda la sesión en Hive.
  Future<UserModel> iniciarSesionPorId(String userId) async {
    final user = _userRepository.getById(userId);
    if (user == null) {
      throw const NotFoundException(
        'El perfil seleccionado no existe en el sistema.',
      );
    }
    await _sessionRepository.saveActiveUserId(user.id);
    return user;
  }

  /// Inicia sesión mediante credencial de acceso (correo de demostración).
  Future<UserModel> iniciarSesionPorCredencial(String credencial) async {
    final normalized = credencial.trim();
    if (normalized.isEmpty) {
      throw const ValidationException(
        'Ingresa un correo de acceso válido.',
        fieldErrors: <String, String>{
          'credential': 'El correo de acceso es obligatorio.',
        },
      );
    }
    final user = _userRepository.getByCredential(normalized);
    if (user == null) {
      throw const NotFoundException(
        'No se encontró un usuario registrado con ese correo.',
      );
    }
    await _sessionRepository.saveActiveUserId(user.id);
    return user;
  }

  /// Cierra la sesión activa y limpia el registro persistente.
  Future<void> cerrarSesion() async {
    await _sessionRepository.clearActiveUserId();
  }
}
