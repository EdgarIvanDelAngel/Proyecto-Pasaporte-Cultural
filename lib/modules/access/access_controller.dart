import 'package:get/get.dart';

import '../../core/app_errors.dart';
import '../../data/models/user_model.dart';
import '../../data/services/session_service.dart';
import '../../routes/app_routes.dart';

/// Controlador del módulo `access`: coordina el inicio de sesión de perfiles demo.
class AccessController extends GetxController {
  final SessionService _sessionService;

  AccessController({required this._sessionService});

  final RxList<UserModel> demoUsers = <UserModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    demoUsers.assignAll(_sessionService.usuariosDisponibles());
  }

  Future<void> signInWithUser(UserModel user) async {
    errorMessage.value = null;
    isLoading.value = true;
    try {
      await _sessionService.iniciarSesionPorId(user.id);
      isLoading.value = false;
      Get.offAllNamed(AppRoutes.home);
    } on AppException catch (error) {
      isLoading.value = false;
      errorMessage.value = error.message;
    }
  }

  Future<void> signInWithCredential(String credential) async {
    errorMessage.value = null;
    isLoading.value = true;
    try {
      await _sessionService.iniciarSesionPorCredencial(credential);
      isLoading.value = false;
      Get.offAllNamed(AppRoutes.home);
    } on AppException catch (error) {
      isLoading.value = false;
      errorMessage.value = error.message;
    }
  }
}
