import 'package:get/get.dart';

import '../../data/services/challenge_service.dart';
import '../../data/services/place_service.dart';
import '../../data/services/session_service.dart';
import 'admin_controller.dart';

class AdminBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AdminController>(
      () => AdminController(
        placeService: Get.find<PlaceService>(),
        challengeService: Get.find<ChallengeService>(),
        sessionService: Get.find<SessionService>(),
      ),
    );
  }
}
