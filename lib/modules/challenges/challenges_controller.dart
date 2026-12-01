import 'package:get/get.dart';

import '../../data/models/challenge_model.dart';
import '../../data/services/challenge_service.dart';
import '../../data/services/session_service.dart';

/// Controlador del módulo `challenges`: retos activos y finalizados con avance calculado.
class ChallengesController extends GetxController {
  final ChallengeService _challengeService;
  final SessionService _sessionService;

  ChallengesController({
    required this._challengeService,
    required this._sessionService,
  });

  final RxList<ChallengeProgress> activeChallenges = <ChallengeProgress>[].obs;
  final RxList<ChallengeProgress> finishedChallenges =
      <ChallengeProgress>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadChallenges();
  }

  void loadChallenges() {
    final user = _sessionService.usuarioActual();
    if (user == null) {
      activeChallenges.clear();
      finishedChallenges.clear();
      return;
    }

    activeChallenges.assignAll(_challengeService.listarActivos(user));
    finishedChallenges.assignAll(_challengeService.listarFinalizados(user));
  }
}
