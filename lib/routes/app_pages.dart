import 'package:get/get.dart';

import '../middlewares/access_middlewares.dart';
import '../modules/access/access_binding.dart';
import '../modules/access/access_view.dart';
import '../modules/admin/admin_binding.dart';
import '../modules/admin/admin_view.dart';
import '../modules/challenges/challenges_binding.dart';
import '../modules/challenges/challenges_view.dart';
import '../modules/checkin/checkin_binding.dart';
import '../modules/checkin/checkin_view.dart';
import '../modules/favorites/favorites_binding.dart';
import '../modules/favorites/favorites_view.dart';
import '../modules/home/home_binding.dart';
import '../modules/home/home_view.dart';
import '../modules/passport/passport_binding.dart';
import '../modules/passport/passport_view.dart';
import '../modules/places/place_detail_view.dart';
import '../modules/places/places_binding.dart';
import '../modules/places/places_view.dart';
import '../modules/profile/profile_binding.dart';
import '../modules/profile/profile_view.dart';
import 'app_routes.dart';

/// Definición declarativa de rutas, bindings por módulo y middlewares de acceso.
class AppPages {
  AppPages._();

  static final List<GetPage<dynamic>> pages = <GetPage<dynamic>>[
    GetPage<dynamic>(
      name: AppRoutes.access,
      page: () => const AccessView(),
      binding: AccessBinding(),
      middlewares: <GetMiddleware>[GuestMiddleware()],
    ),
    GetPage<dynamic>(
      name: AppRoutes.home,
      page: () => const HomeView(),
      binding: HomeBinding(),
      middlewares: <GetMiddleware>[SessionMiddleware()],
    ),
    GetPage<dynamic>(
      name: AppRoutes.places,
      page: () => const PlacesView(),
      binding: PlacesBinding(),
      middlewares: <GetMiddleware>[SessionMiddleware()],
    ),
    GetPage<dynamic>(
      name: AppRoutes.placeDetail,
      page: () => const PlaceDetailView(),
      binding: PlacesBinding(),
      middlewares: <GetMiddleware>[SessionMiddleware()],
    ),
    GetPage<dynamic>(
      name: AppRoutes.favorites,
      page: () => const FavoritesView(),
      binding: FavoritesBinding(),
      middlewares: <GetMiddleware>[SessionMiddleware()],
    ),
    GetPage<dynamic>(
      name: AppRoutes.checkin,
      page: () => const CheckinView(),
      binding: CheckinBinding(),
      middlewares: <GetMiddleware>[SessionMiddleware()],
    ),
    GetPage<dynamic>(
      name: AppRoutes.passport,
      page: () => const PassportView(),
      binding: PassportBinding(),
      middlewares: <GetMiddleware>[SessionMiddleware()],
    ),
    GetPage<dynamic>(
      name: AppRoutes.challenges,
      page: () => const ChallengesView(),
      binding: ChallengesBinding(),
      middlewares: <GetMiddleware>[SessionMiddleware()],
    ),
    GetPage<dynamic>(
      name: AppRoutes.profile,
      page: () => const ProfileView(),
      binding: ProfileBinding(),
      middlewares: <GetMiddleware>[SessionMiddleware()],
    ),
    GetPage<dynamic>(
      name: AppRoutes.admin,
      page: () => const AdminView(),
      binding: AdminBinding(),
      middlewares: <GetMiddleware>[SessionMiddleware(), EditorRoleMiddleware()],
    ),
  ];
}
