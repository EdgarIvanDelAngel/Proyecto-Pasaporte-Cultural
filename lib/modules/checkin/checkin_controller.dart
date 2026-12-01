import 'package:get/get.dart';

import '../../core/app_errors.dart';
import '../../data/models/place_model.dart';
import '../../data/models/visit_model.dart';
import '../../data/services/checkin_service.dart';
import '../../data/services/place_service.dart';
import '../../data/services/session_service.dart';

/// Controlador del módulo `checkin`: coordina el registro de visitas mediante código.
class CheckinController extends GetxController {
  final PlaceService _placeService;
  final CheckinService _checkinService;
  final SessionService _sessionService;

  CheckinController({
    required this._placeService,
    required this._checkinService,
    required this._sessionService,
  });

  final RxList<PlaceModel> activePlaces = <PlaceModel>[].obs;
  final RxnString selectedPlaceId = RxnString();
  final RxBool isSubmitting = false.obs;
  final RxnString errorMessage = RxnString();
  final Rxn<VisitModel> lastRegisteredVisit = Rxn<VisitModel>();
  final Rxn<PlaceModel> lastVisitedPlace = Rxn<PlaceModel>();

  @override
  void onInit() {
    super.onInit();
    loadActivePlaces();
    final arg = Get.arguments;
    if (arg is String && activePlaces.any((p) => p.id == arg)) {
      selectedPlaceId.value = arg;
    } else if (activePlaces.isNotEmpty) {
      selectedPlaceId.value = activePlaces.first.id;
    }
  }

  void loadActivePlaces() {
    activePlaces.assignAll(_placeService.buscar());
  }

  void selectPlace(String? placeId) {
    selectedPlaceId.value = placeId;
    errorMessage.value = null;
  }

  /// Registra una visita validando todas las reglas en [CheckinService].
  ///
  /// En caso de error, conserva el código que el usuario capturó (Regla 10).
  Future<bool> submitCheckin(String code) async {
    errorMessage.value = null;
    lastRegisteredVisit.value = null;
    lastVisitedPlace.value = null;

    final placeId = selectedPlaceId.value;
    if (placeId == null || placeId.isEmpty) {
      errorMessage.value = 'Selecciona un lugar cultural activo.';
      return false;
    }

    isSubmitting.value = true;
    try {
      final user = _sessionService.usuarioActual();
      final visit = await _checkinService.registrar(user, placeId, code);
      lastRegisteredVisit.value = visit;
      lastVisitedPlace.value = _placeService.obtenerOpcional(placeId);
      isSubmitting.value = false;
      return true;
    } on AppException catch (error) {
      isSubmitting.value = false;
      errorMessage.value = error.message;
      return false;
    }
  }
}
