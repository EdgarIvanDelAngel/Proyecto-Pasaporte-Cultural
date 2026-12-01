import 'package:get/get.dart';

import '../../data/services/favorite_service.dart';
import '../../data/services/session_service.dart';
import '../../data/services/visit_service.dart';
import 'profile_controller.dart';

class ProfileBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProfileController>(
      () => ProfileController(
        sessionService: Get.find<SessionService>(),
        visitService: Get.find<VisitService>(),
        favoriteService: Get.find<FavoriteService>(),
      ),
    );
  }
}
