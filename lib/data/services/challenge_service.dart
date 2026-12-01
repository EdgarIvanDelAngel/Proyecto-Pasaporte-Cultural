import 'dart:math' as math;

import '../../core/app_errors.dart';
import '../../core/cultural_category.dart';
import '../../core/date_helper.dart';
import '../../core/validators.dart';
import '../models/challenge_model.dart';
import '../models/user_model.dart';
import '../repositories/challenge_repository.dart';
import '../repositories/place_repository.dart';
import '../repositories/visit_repository.dart';
import 'authorization_service.dart';

/// Datos de entrada para crear o editar un reto cultural.
class ChallengeInput {
  final String? id;
  final String title;
  final String description;
  final CulturalCategory category;
  final int goal;
  final DateTime startDate;
  final DateTime endDate;
  final bool isActive;

  const ChallengeInput({
    this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.goal,
    required this.startDate,
    required this.endDate,
    this.isActive = true,
  });
}

/// Servicio de dominio para retos culturales y cálculo dinámico de progreso.
class ChallengeService {
  final ChallengeRepository _challengeRepository;
  final VisitRepository _visitRepository;
  final PlaceRepository _placeRepository;
  final AuthorizationService _authorizationService;
  final Clock _clock;

  ChallengeService({
    required this._challengeRepository,
    required this._visitRepository,
    required this._placeRepository,
    required this._authorizationService,
    this._clock = DateTime.now,
  });

  /// Operación obligatoria: `Retos.calcularAvance(usuario, reto) -> cantidad de lugares distintos`.
  ///
  /// Reglas 6 y 7:
  /// - Consulta dinámicamente las visitas existentes del usuario.
  /// - Cuenta lugares distintos de la categoría del reto dentro de `[startDate, endDate]` inclusive.
  /// - Varias visitas al mismo lugar cuentan una sola vez.
  /// - El avance devuelto no supera la meta del reto.
  int calcularAvance(UserModel? usuario, ChallengeModel reto) {
    return calcularProgresoDetallado(usuario, reto).progress;
  }

  /// Calcula el objeto [ChallengeProgress] completo a partir de las visitas reales.
  ChallengeProgress calcularProgresoDetallado(
    UserModel? usuario,
    ChallengeModel reto,
  ) {
    final actor = _authorizationService.requireAuthenticated(usuario);
    final userVisits = _visitRepository.getByUser(actor.id);

    final distinctPlaceIds = <String>{};
    for (final visit in userVisits) {
      if (!DateHelper.isWithinInclusiveRange(
        visit.visitedAt,
        reto.startDate,
        reto.endDate,
      )) {
        continue;
      }

      final place = _placeRepository.getById(visit.placeId);
      if (place != null && place.category == reto.category) {
        distinctPlaceIds.add(place.id);
      }
    }

    final rawDistinct = distinctPlaceIds.length;
    final capped = math.min(rawDistinct, reto.goal);

    return ChallengeProgress(
      challenge: reto,
      progress: capped,
      totalDistinctVisited: rawDistinct,
    );
  }

  /// Lista todos los retos activos con su progreso para el usuario.
  List<ChallengeProgress> listarActivos(UserModel? usuario, {int? limite}) {
    final now = _clock();
    final active = _challengeRepository
        .getAll()
        .where((challenge) => challenge.isCurrentlyActive(now))
        .map((challenge) => calcularProgresoDetallado(usuario, challenge))
        .toList(growable: false);

    if (limite != null && active.length > limite) {
      return List<ChallengeProgress>.unmodifiable(active.take(limite));
    }
    return List<ChallengeProgress>.unmodifiable(active);
  }

  /// Lista todos los retos finalizados con su progreso para el usuario.
  List<ChallengeProgress> listarFinalizados(UserModel? usuario) {
    final now = _clock();
    return _challengeRepository
        .getAll()
        .where((challenge) => challenge.isFinished(now))
        .map((challenge) => calcularProgresoDetallado(usuario, challenge))
        .toList(growable: false);
  }

  /// Lista todos los retos para el panel de administración del editor.
  List<ChallengeModel> listarTodosParaAdmin(UserModel? usuarioEditor) {
    _authorizationService.requireEditor(usuarioEditor);
    return _challengeRepository.getAll();
  }

  /// Crea o edita un reto cultural validando permisos de editor y reglas 5 y 10.
  Future<ChallengeModel> guardar(
    ChallengeInput datos,
    UserModel? usuarioEditor,
  ) async {
    _authorizationService.requireEditor(usuarioEditor);

    final errors = <String, String>{};
    final titleErr = Validators.requiredText(
      datos.title,
      fieldLabel: 'El título',
    );
    if (titleErr != null) errors['title'] = titleErr;

    final descErr = Validators.requiredText(
      datos.description,
      fieldLabel: 'La descripción',
      minLength: 8,
    );
    if (descErr != null) errors['description'] = descErr;

    final goalErr = Validators.positiveGoal(datos.goal);
    if (goalErr != null) errors['goal'] = goalErr;

    final rangeErr = Validators.dateRange(datos.startDate, datos.endDate);
    if (rangeErr != null) errors['dateRange'] = rangeErr;

    if (errors.isNotEmpty) {
      throw ValidationException(
        'Corrige los datos del reto antes de guardar.',
        fieldErrors: errors,
      );
    }

    final existingId = datos.id?.trim();
    final resolvedId = (existingId != null && existingId.isNotEmpty)
        ? existingId
        : 'chg_${DateTime.now().microsecondsSinceEpoch}';

    final challenge = ChallengeModel(
      id: resolvedId,
      title: datos.title.trim(),
      description: datos.description.trim(),
      category: datos.category,
      goal: datos.goal,
      startDate: DateHelper.normalizeLocalDate(datos.startDate),
      endDate: DateHelper.normalizeLocalDate(datos.endDate),
      isActive: datos.isActive,
    );

    await _challengeRepository.save(challenge);
    return challenge;
  }
}
