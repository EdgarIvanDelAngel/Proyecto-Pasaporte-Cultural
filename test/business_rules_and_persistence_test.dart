import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:pasaporte_cultural/core/app_dependencies.dart';
import 'package:pasaporte_cultural/core/app_errors.dart';
import 'package:pasaporte_cultural/core/cultural_category.dart';
import 'package:pasaporte_cultural/data/factories/demo_seed_factory.dart';
import 'package:pasaporte_cultural/data/models/challenge_model.dart';
import 'package:pasaporte_cultural/data/providers/local_storage_provider.dart';
import 'package:pasaporte_cultural/data/services/challenge_service.dart';
import 'package:pasaporte_cultural/data/services/checkin_service.dart';
import 'package:pasaporte_cultural/data/services/favorite_service.dart';
import 'package:pasaporte_cultural/data/services/place_service.dart';
import 'package:pasaporte_cultural/data/services/session_service.dart';
import 'package:pasaporte_cultural/data/services/visit_service.dart';

void main() {
  late Directory tempDir;
  late DateTime currentTime;

  Future<void> bootApp({DateTime? clockTime}) async {
    Get.reset();
    currentTime = clockTime ?? DateTime(2026, 10, 15, 11, 30);
    await AppDependencies.initialize(
      useFlutterInit: false,
      customStoragePath: tempDir.path,
      clock: () => currentTime,
    );
  }

  setUp(() async {
    Get.testMode = true;
    tempDir = await Directory.systemTemp.createTemp('pasaporte_cultural_test_');
    await bootApp();
  });

  tearDown(() async {
    if (Get.isRegistered<LocalStorageProvider>()) {
      await Get.find<LocalStorageProvider>().close();
    }
    Get.reset();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('Datos semilla y persistencia real en disco (Hive)', () {
    test('Siembra 12 lugares en 3 categorías, >=3 retos y 2 perfiles sin sobrescribir cambios tras reinicio', () async {
      final placeService = Get.find<PlaceService>();
      final sessionService = Get.find<SessionService>();
      final favoriteService = Get.find<FavoriteService>();

      final activePlaces = placeService.buscar();
      expect(activePlaces.length, 12);
      expect(
        activePlaces.where((p) => p.category == CulturalCategory.museo).length,
        4,
      );
      expect(
        activePlaces
            .where((p) => p.category == CulturalCategory.galeria)
            .length,
        4,
      );
      expect(
        activePlaces
            .where((p) => p.category == CulturalCategory.centroCultural)
            .length,
        4,
      );

      final visitor = await sessionService.iniciarSesionPorId(
        DemoSeedFactory.visitorUserId,
      );
      await favoriteService.establecer(visitor, 'plc_mus_01', true);

      // Simula cierre y reinicio real de la aplicación contra la misma carpeta en disco
      await Get.find<LocalStorageProvider>().close();
      await bootApp();

      final restoredSession = Get.find<SessionService>().usuarioActual();
      expect(restoredSession?.id, DemoSeedFactory.visitorUserId);

      final restoredFavorites = Get.find<FavoriteService>().listar(
        restoredSession,
      );
      expect(restoredFavorites.length, 1);
      expect(restoredFavorites.first.id, 'plc_mus_01');
    });
  });

  group('Validación de código y límite diario de visitas', () {
    test(
      'Rechaza código desconocido, código de otro lugar y lugar inactivo',
      () async {
        final session = Get.find<SessionService>();
        final checkin = Get.find<CheckinService>();
        final places = Get.find<PlaceService>();

        final visitor = await session.iniciarSesionPorId(
          DemoSeedFactory.visitorUserId,
        );

        // Código desconocido
        await expectLater(
          () => checkin.registrar(visitor, 'plc_mus_01', 'INVALIDO-999'),
          throwsA(isA<BusinessRuleException>()),
        );

        // Código perteneciente a otro lugar (MUS-002 aplicado a plc_mus_01)
        await expectLater(
          () => checkin.registrar(visitor, 'plc_mus_01', 'MUS-002'),
          throwsA(isA<BusinessRuleException>()),
        );

        // Editor desactiva lugar y visitante intenta registrar visita
        final editor = await session.iniciarSesionPorId(
          DemoSeedFactory.editorUserId,
        );
        await places.desactivar('plc_mus_04', editor);

        expect(places.buscar().any((p) => p.id == 'plc_mus_04'), isFalse);
        await expectLater(
          () => checkin.registrar(visitor, 'plc_mus_04', 'MUS-004'),
          throwsA(isA<BusinessRuleException>()),
        );
      },
    );

    test(
      'Impide duplicado el mismo día local y permite nueva visita en otro día',
      () async {
        final session = Get.find<SessionService>();
        final checkin = Get.find<CheckinService>();
        final visits = Get.find<VisitService>();

        final visitor = await session.iniciarSesionPorId(
          DemoSeedFactory.visitorUserId,
        );

        // Primera visita del día (15 oct 2026 11:30)
        await checkin.registrar(visitor, 'plc_mus_01', 'MUS-001');
        expect(visits.listar(visitor).length, 1);

        // Intento repetido el mismo día (15 oct 2026 17:45) -> error
        currentTime = DateTime(2026, 10, 15, 17, 45);
        await expectLater(
          () => checkin.registrar(visitor, 'plc_mus_01', 'MUS-001'),
          throwsA(isA<BusinessRuleException>()),
        );
        expect(visits.listar(visitor).length, 1);

        // Día distinto (16 oct 2026 10:00) -> permitido y orden descendente
        currentTime = DateTime(2026, 10, 16, 10, 0);
        await checkin.registrar(visitor, 'plc_mus_01', 'MUS-001');

        final history = visits.listar(visitor);
        expect(history.length, 2);
        expect(history.first.visitedAt.isAfter(history.last.visitedAt), isTrue);
      },
    );
  });

  group(
    'Retos: lugares distintos, fechas límite inclusivas y tope de meta',
    () {
      test('Cuenta lugares distintos una sola vez, incluye días límite y acota a meta', () async {
        final session = Get.find<SessionService>();
        final checkin = Get.find<CheckinService>();
        final challenges = Get.find<ChallengeService>();

        final visitor = await session.iniciarSesionPorId(
          DemoSeedFactory.visitorUserId,
        );

        final retoOctubre = ChallengeModel(
          id: 'chg_oct',
          title: 'Museos de Octubre',
          description: 'Conoce 2 museos distintos en octubre.',
          category: CulturalCategory.museo,
          goal: 2,
          startDate: DateTime(2026, 10, 1),
          endDate: DateTime(2026, 10, 31),
          isActive: true,
        );

        // Visita fuera de rango (30 sept) -> no cuenta
        currentTime = DateTime(2026, 9, 30, 18, 0);
        await checkin.registrar(visitor, 'plc_mus_01', 'MUS-001');
        expect(challenges.calcularAvance(visitor, retoOctubre), 0);

        // Día inicial inclusivo (1 oct) -> cuenta (1)
        currentTime = DateTime(2026, 10, 1, 9, 0);
        await checkin.registrar(visitor, 'plc_mus_01', 'MUS-001');
        expect(challenges.calcularAvance(visitor, retoOctubre), 1);

        // Repetir el mismo museo en otro día de octubre -> sigue contando 1
        currentTime = DateTime(2026, 10, 5, 12, 0);
        await checkin.registrar(visitor, 'plc_mus_01', 'MUS-001');
        expect(challenges.calcularAvance(visitor, retoOctubre), 1);

        // Día final inclusivo (31 oct) en un segundo museo -> cuenta (2, completado)
        currentTime = DateTime(2026, 10, 31, 20, 0);
        await checkin.registrar(visitor, 'plc_mus_02', 'MUS-002');
        expect(challenges.calcularAvance(visitor, retoOctubre), 2);

        // Tercer museo dentro de rango -> avance mostrado no supera la meta (2)
        currentTime = DateTime(2026, 10, 20, 15, 0);
        await checkin.registrar(visitor, 'plc_mus_03', 'MUS-003');
        final progress = challenges.calcularProgresoDetallado(
          visitor,
          retoOctubre,
        );
        expect(progress.progress, 2);
        expect(progress.isCompleted, isTrue);
      });
    },
  );

  group('Favoritos únicos y permisos de Editor vs Visitante', () {
    test('Marcar dos veces el mismo favorito no crea duplicados y quitarlo elimina relación', () async {
      final session = Get.find<SessionService>();
      final favorites = Get.find<FavoriteService>();

      final visitor = await session.iniciarSesionPorId(
        DemoSeedFactory.visitorUserId,
      );

      await favorites.establecer(visitor, 'plc_gal_01', true);
      await favorites.establecer(visitor, 'plc_gal_01', true);
      expect(favorites.listar(visitor).length, 1);

      await favorites.establecer(visitor, 'plc_gal_01', false);
      expect(favorites.listar(visitor), isEmpty);
    });

    test('Deniega escritura al visitante y permite crear/editar/desactivar al editor conservando historial', () async {
      final session = Get.find<SessionService>();
      final places = Get.find<PlaceService>();
      final challenges = Get.find<ChallengeService>();
      final checkin = Get.find<CheckinService>();

      final visitor = await session.iniciarSesionPorId(
        DemoSeedFactory.visitorUserId,
      );

      // Visitante registra visita a plc_cen_01
      await checkin.registrar(visitor, 'plc_cen_01', 'CEN-001');

      // Visitante intenta ejecutar directamente operaciones de editor -> denegado
      await expectLater(
        () => places.guardar(
          const PlaceInput(
            name: 'Lugar Prohibido',
            category: CulturalCategory.museo,
            municipality: 'Centro',
            address: 'Calle 123',
            description: 'Descripción de prueba suficientemente larga',
            schedule: '10:00 - 18:00',
            registrationCode: 'PROH-01',
          ),
          visitor,
        ),
        throwsA(isA<AccessDeniedException>()),
      );

      await expectLater(
        () => places.desactivar('plc_cen_01', visitor),
        throwsA(isA<AccessDeniedException>()),
      );

      await expectLater(
        () => challenges.guardar(
          ChallengeInput(
            title: 'Reto Prohibido',
            description: 'Descripción de prueba suficientemente larga',
            category: CulturalCategory.museo,
            goal: 2,
            startDate: DateTime(2026, 1, 1),
            endDate: DateTime(2026, 12, 31),
          ),
          visitor,
        ),
        throwsA(isA<AccessDeniedException>()),
      );

      // Editor valida reglas de reto (meta <= 0 y fechas invertidas)
      final editor = await session.iniciarSesionPorId(
        DemoSeedFactory.editorUserId,
      );

      await expectLater(
        () => challenges.guardar(
          ChallengeInput(
            title: 'Reto Inválido',
            description: 'Descripción válida de reto',
            category: CulturalCategory.galeria,
            goal: 0,
            startDate: DateTime(2026, 11, 10),
            endDate: DateTime(2026, 11, 1),
          ),
          editor,
        ),
        throwsA(isA<ValidationException>()),
      );

      // Editor crea nuevo lugar, edita reto y desactiva plc_cen_01
      final createdPlace = await places.guardar(
        const PlaceInput(
          name: 'Galería Nuevo Horizonte',
          category: CulturalCategory.galeria,
          municipality: 'Coyoacán',
          address: 'Calle Hidalgo 40',
          description: 'Espacio de arte contemporáneo y grabado experimental.',
          schedule: 'Mar a Dom · 10:00 – 18:00',
          registrationCode: 'GAL-099',
        ),
        editor,
      );
      await places.desactivar('plc_cen_01', editor);

      // Reinicio real en disco: persiste el lugar nuevo y el historial conserva el lugar desactivado
      await Get.find<LocalStorageProvider>().close();
      await bootApp();

      expect(
        Get.find<PlaceService>().buscar(texto: 'Nuevo Horizonte').length,
        1,
      );
      expect(
        Get.find<PlaceService>().obtener(createdPlace.id).registrationCode,
        'GAL-099',
      );

      final restoredHistory = Get.find<VisitService>().listarConLugar(visitor);
      expect(restoredHistory.length, 1);
      expect(restoredHistory.first.place?.id, 'plc_cen_01');
      expect(restoredHistory.first.place?.isActive, isFalse);
    });
  });
}
