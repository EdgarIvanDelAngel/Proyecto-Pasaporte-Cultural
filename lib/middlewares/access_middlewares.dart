import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../data/services/session_service.dart';
import '../routes/app_routes.dart';

/// Guarda de invitado: si ya existe sesión activa, redirige al resumen (`/home`).
class GuestMiddleware extends GetMiddleware {
  GuestMiddleware({super.priority = 1});

  @override
  RouteSettings? redirect(String? route) {
    if (!Get.isRegistered<SessionService>()) return null;
    final session = Get.find<SessionService>();
    if (session.haySesionActiva) {
      return const RouteSettings(name: AppRoutes.home);
    }
    return null;
  }
}

/// Guarda de sesión: exige un usuario identificado para acceder a rutas protegidas.
class SessionMiddleware extends GetMiddleware {
  SessionMiddleware({super.priority = 1});

  @override
  RouteSettings? redirect(String? route) {
    if (!Get.isRegistered<SessionService>()) {
      return const RouteSettings(name: AppRoutes.access);
    }
    final session = Get.find<SessionService>();
    if (!session.haySesionActiva) {
      return const RouteSettings(name: AppRoutes.access);
    }
    return null;
  }
}

/// Guarda de rol Editor: protege el módulo de administración a nivel de navegación.
///
/// Complementa la validación de permisos en `AuthorizationService` (doble capa, Regla 9).
class EditorRoleMiddleware extends GetMiddleware {
  EditorRoleMiddleware({super.priority = 2});

  @override
  RouteSettings? redirect(String? route) {
    if (!Get.isRegistered<SessionService>()) {
      return const RouteSettings(name: AppRoutes.access);
    }
    final user = Get.find<SessionService>().usuarioActual();
    if (user == null) {
      return const RouteSettings(name: AppRoutes.access);
    }
    if (!user.isEditor) {
      return const RouteSettings(name: AppRoutes.home);
    }
    return null;
  }
}
