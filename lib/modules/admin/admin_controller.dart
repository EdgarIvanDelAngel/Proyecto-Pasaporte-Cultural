import 'package:get/get.dart';

import '../../core/app_errors.dart';
import '../../data/models/challenge_model.dart';
import '../../data/models/place_model.dart';
import '../../data/services/challenge_service.dart';
import '../../data/services/place_service.dart';
import '../../data/services/session_service.dart';

/// Controlador del módulo `admin`: alta, edición y desactivación de lugares y retos.
class AdminController extends GetxController {
  final PlaceService _placeService;
  final ChallengeService _challengeService;
  final SessionService _sessionService;

  AdminController({
    required this._placeService,
    required this._challengeService,
    required this._sessionService,
  });

  final RxList<PlaceModel> allPlaces = <PlaceModel>[].obs;
  final RxList<ChallengeModel> allChallenges = <ChallengeModel>[].obs;
  final RxnString accessError = RxnString();

  @override
  void onInit() {
    super.onInit();
    refreshAll();
  }

  void refreshAll() {
    accessError.value = null;
    try {
      final user = _sessionService.usuarioActual();
      allPlaces.assignAll(_placeService.listarTodosParaAdmin(user));
      allChallenges.assignAll(_challengeService.listarTodosParaAdmin(user));
    } on AppException catch (error) {
      accessError.value = error.message;
      allPlaces.clear();
      allChallenges.clear();
    }
  }

  /// Guarda (crea o edita) un lugar delegando validaciones y permisos en [PlaceService].
  Future<PlaceModel> savePlace(PlaceInput input) async {
    final user = _sessionService.usuarioActual();
    final saved = await _placeService.guardar(input, user);
    refreshAll();
    return saved;
  }

  /// Desactiva un lugar preservando su historial de visitas.
  Future<void> deactivatePlace(String placeId) async {
    final user = _sessionService.usuarioActual();
    await _placeService.desactivar(placeId, user);
    refreshAll();
  }

  /// Reactiva un lugar previamente desactivado.
  Future<void> activatePlace(String placeId) async {
    final user = _sessionService.usuarioActual();
    await _placeService.activar(placeId, user);
    refreshAll();
  }

  /// Guarda (crea o edita) un reto delegando validaciones y permisos en [ChallengeService].
  Future<ChallengeModel> saveChallenge(ChallengeInput input) async {
    final user = _sessionService.usuarioActual();
    final saved = await _challengeService.guardar(input, user);
    refreshAll();
    return saved;
  }
}
