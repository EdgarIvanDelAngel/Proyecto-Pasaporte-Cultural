import '../../core/app_errors.dart';
import '../../core/date_helper.dart';
import '../../core/validators.dart';
import '../models/user_model.dart';
import '../models/visit_model.dart';
import '../repositories/place_repository.dart';
import '../repositories/visit_repository.dart';
import 'authorization_service.dart';

/// Servicio de dominio para el registro de visitas mediante código único del lugar.
class CheckinService {
  final PlaceRepository _placeRepository;
  final VisitRepository _visitRepository;
  final AuthorizationService _authorizationService;
  final Clock _clock;

  CheckinService({
    required this._placeRepository,
    required this._visitRepository,
    required this._authorizationService,
    this._clock = DateTime.now,
  });

  /// Operación obligatoria: `Registro.registrar(usuario, lugar, código) -> visita o error`.
  ///
  /// Flujo estricto:
  /// 1. Verificar sesión autenticada.
  /// 2. Validar código proporcionado.
  /// 3. Obtener el lugar solicitado.
  /// 4. Comprobar que el lugar está activo (Regla 1).
  /// 5. Verificar que el código corresponda exactamente a ese lugar (Regla 2).
  /// 6. Verificar que no exista ya una visita del mismo usuario y lugar en el mismo día local (Regla 3).
  /// 7. Guardar y devolver la nueva visita.
  Future<VisitModel> registrar(
    UserModel? usuario,
    String lugarId,
    String codigo,
  ) async {
    final actor = _authorizationService.requireAuthenticated(usuario);
    final normalizedCode = Validators.normalizeCode(codigo);

    if (normalizedCode.isEmpty) {
      throw const ValidationException(
        'Debes ingresar el código de registro del lugar.',
        fieldErrors: <String, String>{
          'code': 'El código de registro es obligatorio.',
        },
      );
    }

    final place = _placeRepository.getById(lugarId);
    if (place == null) {
      throw const NotFoundException(
        'El lugar seleccionado no existe en el catálogo.',
      );
    }

    if (!place.isActive) {
      throw BusinessRuleException(
        'El lugar "${place.name}" está inactivo y no acepta nuevas visitas.',
      );
    }

    if (!place.matchesCode(normalizedCode)) {
      final anotherPlace = _placeRepository.getByCode(normalizedCode);
      if (anotherPlace != null && anotherPlace.id != place.id) {
        throw BusinessRuleException(
          'El código "$normalizedCode" pertenece a otro espacio cultural y no a "${place.name}".',
        );
      }
      throw BusinessRuleException(
        'El código "$normalizedCode" no es válido para "${place.name}".',
      );
    }

    final now = _clock();
    final existingVisits = _visitRepository.getByUser(actor.id);
    final alreadyVisitedToday = existingVisits.any(
      (visit) =>
          visit.placeId == place.id &&
          DateHelper.isSameLocalDay(visit.visitedAt, now),
    );

    if (alreadyVisitedToday) {
      throw BusinessRuleException(
        'Ya registraste una visita a "${place.name}" el día de hoy (${DateHelper.formatDate(now)}). Podrás registrar otra en un día distinto.',
      );
    }

    final newVisit = VisitModel(
      id: 'vis_${now.microsecondsSinceEpoch}_${actor.id}_${place.id}',
      userId: actor.id,
      placeId: place.id,
      visitedAt: now,
    );

    await _visitRepository.save(newVisit);
    return newVisit;
  }
}
