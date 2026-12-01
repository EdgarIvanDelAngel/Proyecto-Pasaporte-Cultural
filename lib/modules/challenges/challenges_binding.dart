import 'package:get/get.dart';

import '../../data/services/challenge_service.dart';
import '../../data/services/session_service.dart';
import 'challenges_controller.dart';

class ChallengesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ChallengesController>(
      () => ChallengesController(
        challengeService: Get.find<ChallengeService>(),
        sessionService: Get.find<SessionService>(),
      ),
    );
  }
}
