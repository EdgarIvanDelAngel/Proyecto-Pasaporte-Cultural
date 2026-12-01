import 'package:get/get.dart';

import '../../data/services/session_service.dart';
import 'access_controller.dart';

class AccessBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AccessController>(
      () => AccessController(sessionService: Get.find<SessionService>()),
    );
  }
}
