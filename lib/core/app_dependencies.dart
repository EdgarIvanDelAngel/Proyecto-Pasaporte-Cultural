import 'package:get/get.dart';

import '../data/factories/demo_seed_factory.dart';
import '../data/providers/local_storage_provider.dart';
import '../data/repositories/challenge_repository.dart';
import '../data/repositories/favorite_repository.dart';
import '../data/repositories/place_repository.dart';
import '../data/repositories/session_repository.dart';
import '../data/repositories/user_repository.dart';
import '../data/repositories/visit_repository.dart';
import '../data/services/authorization_service.dart';
import '../data/services/challenge_service.dart';
import '../data/services/checkin_service.dart';
import '../data/services/favorite_service.dart';
import '../data/services/place_service.dart';
import '../data/services/session_service.dart';
import '../data/services/visit_service.dart';
import 'date_helper.dart';

/// Inicializa y registra en GetX el contenedor de persistencia, repositorios y servicios.
class AppDependencies {
  AppDependencies._();

  static Future<void> initialize({
    LocalStorageProvider? storageProvider,
    Clock clock = DateTime.now,
    bool useFlutterInit = true,
    String? customStoragePath,
  }) async {
    final storage = storageProvider ?? LocalStorageProvider();
    if (!storage.isInitialized) {
      if (useFlutterInit) {
        await storage.initializeFlutter();
      } else if (customStoragePath != null) {
        await storage.initializeAtPath(customStoragePath);
      } else {
        await storage.initializeFlutter();
      }
    }

    Get.put<LocalStorageProvider>(storage, permanent: true);

    final userRepo = Get.put<UserRepository>(
      UserRepository(storage),
      permanent: true,
    );
    final placeRepo = Get.put<PlaceRepository>(
      PlaceRepository(storage),
      permanent: true,
    );
    final visitRepo = Get.put<VisitRepository>(
      VisitRepository(storage),
      permanent: true,
    );
    final favoriteRepo = Get.put<FavoriteRepository>(
      FavoriteRepository(storage),
      permanent: true,
    );
    final challengeRepo = Get.put<ChallengeRepository>(
      ChallengeRepository(storage),
      permanent: true,
    );
    final sessionRepo = Get.put<SessionRepository>(
      SessionRepository(storage),
      permanent: true,
    );

    final seedFactory = DemoSeedFactory(
      storage: storage,
      userRepository: userRepo,
      placeRepository: placeRepo,
      challengeRepository: challengeRepo,
      clock: clock,
    );
    await seedFactory.seedIfNeeded();

    const authService = AuthorizationService();
    Get.put<AuthorizationService>(authService, permanent: true);

    Get.put<SessionService>(
      SessionService(userRepository: userRepo, sessionRepository: sessionRepo),
      permanent: true,
    );

    Get.put<PlaceService>(
      PlaceService(
        placeRepository: placeRepo,
        authorizationService: authService,
      ),
      permanent: true,
    );

    Get.put<FavoriteService>(
      FavoriteService(
        favoriteRepository: favoriteRepo,
        placeRepository: placeRepo,
        authorizationService: authService,
        clock: clock,
      ),
      permanent: true,
    );

    Get.put<CheckinService>(
      CheckinService(
        placeRepository: placeRepo,
        visitRepository: visitRepo,
        authorizationService: authService,
        clock: clock,
      ),
      permanent: true,
    );

    Get.put<VisitService>(
      VisitService(
        visitRepository: visitRepo,
        placeRepository: placeRepo,
        authorizationService: authService,
      ),
      permanent: true,
    );

    Get.put<ChallengeService>(
      ChallengeService(
        challengeRepository: challengeRepo,
        visitRepository: visitRepo,
        placeRepository: placeRepo,
        authorizationService: authService,
        clock: clock,
      ),
      permanent: true,
    );
  }
}
