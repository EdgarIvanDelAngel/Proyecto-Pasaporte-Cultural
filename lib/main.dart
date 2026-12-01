import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'core/app_constants.dart';
import 'core/app_dependencies.dart';
import 'core/app_theme.dart';
import 'data/services/session_service.dart';
import 'routes/app_pages.dart';
import 'routes/app_routes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppDependencies.initialize(useFlutterInit: true);

  final hasSession = Get.find<SessionService>().haySesionActiva;
  runApp(
    PasaporteCulturalApp(
      initialRoute: hasSession ? AppRoutes.home : AppRoutes.access,
    ),
  );
}

class PasaporteCulturalApp extends StatelessWidget {
  final String initialRoute;

  const PasaporteCulturalApp({super.key, this.initialRoute = AppRoutes.access});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: AppConstants.appName,
      theme: AppTheme.lightTheme,
      initialRoute: initialRoute,
      getPages: AppPages.pages,
    );
  }
}
