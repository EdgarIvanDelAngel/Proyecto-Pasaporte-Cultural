import 'package:get/get.dart';

import '../../data/services/session_service.dart';
import '../../data/services/visit_service.dart';

/// Controlador del módulo `passport`: historial personal de visitas con filtro mensual.
class PassportController extends GetxController {
  final VisitService _visitService;
  final SessionService _sessionService;

  PassportController({
    required this._visitService,
    required this._sessionService,
  });

  final RxList<VisitWithPlace> visits = <VisitWithPlace>[].obs;
  final RxList<String> availableMonths = <String>[].obs;
  final RxnString selectedMonth = RxnString();

  @override
  void onInit() {
    super.onInit();
    loadVisits();
  }

  void loadVisits() {
    final user = _sessionService.usuarioActual();
    if (user == null) {
      visits.clear();
      availableMonths.clear();
      return;
    }

    availableMonths.assignAll(_visitService.listarMesesDisponibles(user));
    visits.assignAll(
      _visitService.listarConLugar(user, mes: selectedMonth.value),
    );
  }

  void selectMonth(String? monthKey) {
    selectedMonth.value = monthKey;
    loadVisits();
  }
}
