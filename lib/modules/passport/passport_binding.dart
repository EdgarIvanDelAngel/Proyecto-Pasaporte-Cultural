import 'package:get/get.dart';

import '../../data/services/session_service.dart';
import '../../data/services/visit_service.dart';
import 'passport_controller.dart';

class PassportBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PassportController>(
      () => PassportController(
        visitService: Get.find<VisitService>(),
        sessionService: Get.find<SessionService>(),
      ),
    );
  }
}
