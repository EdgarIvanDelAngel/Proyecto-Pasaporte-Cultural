import '../../core/date_helper.dart';
import '../models/place_model.dart';
import '../models/user_model.dart';
import '../models/visit_model.dart';
import '../repositories/place_repository.dart';
import '../repositories/visit_repository.dart';
import 'authorization_service.dart';

/// Proyección de una visita con su lugar asociado para el Pasaporte.
class VisitWithPlace {
  final VisitModel visit;
  final PlaceModel? place;

  const VisitWithPlace({required this.visit, required this.place});

  String get placeName =>
      place?.name ?? 'Lugar no disponible (${visit.placeId})';
}

/// Servicio de dominio para consultas del Pasaporte e historial de visitas.
class VisitService {
  final VisitRepository _visitRepository;
  final PlaceRepository _placeRepository;
  final AuthorizationService _authorizationService;

  VisitService({
    required this._visitRepository,
    required this._placeRepository,
    required this._authorizationService,
  });

  /// Operación obligatoria: `Visitas.listar(usuario, mes opcional) -> visitas ordenadas`.
  ///
  /// Ordena en fecha descendente y filtra opcionalmente por `mes` en formato `YYYY-MM`.
  List<VisitModel> listar(UserModel? usuario, {String? mes}) {
    final actor = _authorizationService.requireAuthenticated(usuario);
    final normalizedMonth = mes?.trim() ?? '';
    final visits = _visitRepository.getByUser(actor.id);

    final filtered = normalizedMonth.isEmpty
        ? visits
        : visits
              .where((v) => DateHelper.monthKey(v.visitedAt) == normalizedMonth)
              .toList(growable: false);

    final sorted = List<VisitModel>.from(filtered)
      ..sort((a, b) => b.visitedAt.compareTo(a.visitedAt));
    return List<VisitModel>.unmodifiable(sorted);
  }

  /// Lista las visitas del usuario enriquecidas con la referencia de su lugar
  /// (incluso si el lugar fue desactivado posteriormente).
  List<VisitWithPlace> listarConLugar(UserModel? usuario, {String? mes}) {
    final visits = listar(usuario, mes: mes);
    return visits
        .map(
          (visit) => VisitWithPlace(
            visit: visit,
            place: _placeRepository.getById(visit.placeId),
          ),
        )
        .toList(growable: false);
  }

  /// Devuelve las claves de mes (`YYYY-MM`) presentes en el historial del usuario.
  List<String> listarMesesDisponibles(UserModel? usuario) {
    final visits = listar(usuario);
    final months =
        visits
            .map((visit) => DateHelper.monthKey(visit.visitedAt))
            .toSet()
            .toList()
          ..sort((a, b) => b.compareTo(a));
    return List<String>.unmodifiable(months);
  }

  /// Total de visitas registradas por el usuario.
  int contarVisitasTotales(UserModel? usuario) => listar(usuario).length;

  /// Total de lugares distintos visitados por el usuario.
  int contarLugaresDistintosVisitados(UserModel? usuario) {
    final visits = listar(usuario);
    return visits.map((visit) => visit.placeId).toSet().length;
  }
}
