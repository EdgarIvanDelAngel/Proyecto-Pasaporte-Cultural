import 'package:get/get.dart';

import '../../data/services/checkin_service.dart';
import '../../data/services/place_service.dart';
import '../../data/services/session_service.dart';
import 'checkin_controller.dart';

class CheckinBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CheckinController>(
      () => CheckinController(
        placeService: Get.find<PlaceService>(),
        checkinService: Get.find<CheckinService>(),
        sessionService: Get.find<SessionService>(),
      ),
    );
  }
}
