import 'package:get/get.dart';

import '../../data/services/favorite_service.dart';
import '../../data/services/session_service.dart';
import 'favorites_controller.dart';

class FavoritesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FavoritesController>(
      () => FavoritesController(
        favoriteService: Get.find<FavoriteService>(),
        sessionService: Get.find<SessionService>(),
      ),
    );
  }
}
