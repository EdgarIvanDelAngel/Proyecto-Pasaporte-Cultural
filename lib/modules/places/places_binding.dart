import 'package:get/get.dart';

import '../../data/services/favorite_service.dart';
import '../../data/services/place_service.dart';
import '../../data/services/session_service.dart';
import 'places_controller.dart';

class PlacesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PlacesController>(
      () => PlacesController(
        placeService: Get.find<PlaceService>(),
        favoriteService: Get.find<FavoriteService>(),
        sessionService: Get.find<SessionService>(),
      ),
    );
  }
}
