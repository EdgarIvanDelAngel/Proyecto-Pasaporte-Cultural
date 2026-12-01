import 'package:get/get.dart';

import '../../data/services/challenge_service.dart';
import '../../data/services/favorite_service.dart';
import '../../data/services/session_service.dart';
import '../../data/services/visit_service.dart';
import 'home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeController>(
      () => HomeController(
        sessionService: Get.find<SessionService>(),
        visitService: Get.find<VisitService>(),
        favoriteService: Get.find<FavoriteService>(),
        challengeService: Get.find<ChallengeService>(),
      ),
    );
  }
}
