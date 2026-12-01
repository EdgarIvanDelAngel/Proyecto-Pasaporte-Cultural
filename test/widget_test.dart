import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:pasaporte_cultural/core/app_dependencies.dart';
import 'package:pasaporte_cultural/main.dart';
import 'package:pasaporte_cultural/routes/app_routes.dart';

void main() {
  late Directory tempDir;

  Future<void> flushDisk(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 60)),
    );
    await tester.pumpAndSettle();
  }

  setUp(() async {
    Get.testMode = true;
    Get.reset();
    tempDir = await Directory.systemTemp.createTemp('pasaporte_widget_test_');
    await AppDependencies.initialize(
      useFlutterInit: false,
      customStoragePath: tempDir.path,
      clock: () => DateTime(2026, 11, 30, 14, 0),
    );
  });

  tearDown(() async {
    Get.reset();
    try {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    } catch (_) {}
  });

  testWidgets(
    'Recorrido completo: acceso visitante -> catálogo/filtros -> favorito -> registro de visita -> pasaporte -> protección admin -> acceso editor',
    timeout: const Timeout(Duration(seconds: 20)),
    (WidgetTester tester) async {
      await tester.pumpWidget(const PasaporteCulturalApp());
      await tester.pumpAndSettle();

      // 1. Pantalla de acceso con selección de perfiles Visitante y Editor
      expect(find.text('Bienvenido a Pasaporte Cultural'), findsOneWidget);
      expect(find.text('Entrar (Visitante)'), findsOneWidget);
      expect(find.text('Entrar (Editor)'), findsOneWidget);

      // Ingresar como Visitante
      await tester.ensureVisible(find.text('Entrar (Visitante)'));
      await tester.tap(find.text('Entrar (Visitante)'));
      await flushDisk(tester);

      // 2. Inicio / Resumen
      expect(find.text('Hola, Elena Sofía Morales'), findsOneWidget);
      expect(find.text('Retos activos'), findsOneWidget);

      // Verificar que visitante no ve Administración y el middleware bloquea /admin
      expect(find.text('Administración'), findsNothing);
      Get.toNamed(AppRoutes.admin);
      await tester.pumpAndSettle();
      expect(find.text('Administración (Editor)'), findsNothing);

      // 3. Ir al catálogo de lugares, buscar y abrir detalle
      await tester.tap(find.text('Catálogo de lugares'));
      await tester.pumpAndSettle();
      expect(find.text('Catálogo de Lugares'), findsOneWidget);
      expect(find.text('12 resultado(s)'), findsOneWidget);

      // Buscar un lugar inexistente para validar estado vacío
      await tester.enterText(find.byType(TextField), 'Museo Inexistente XYZ');
      await tester.pumpAndSettle();
      expect(find.text('No se encontraron lugares'), findsOneWidget);

      // Restablecer filtros y buscar Museo de Historia y Memoria
      await tester.tap(find.text('Restablecer filtros'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Historia y Memoria');
      await tester.pumpAndSettle();
      expect(find.text('Museo de Historia y Memoria'), findsOneWidget);

      // Abrir detalle, guardar favorito e ir a registrar visita
      await tester.tap(find.text('Museo de Historia y Memoria'));
      await tester.pumpAndSettle();
      expect(find.text('Detalle del Lugar'), findsOneWidget);

      await tester.ensureVisible(find.text('Guardar favorito'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Guardar favorito'));
      await flushDisk(tester);
      expect(find.text('Quitar favorito'), findsOneWidget);

      // Avanzar para descartar el SnackBar antes de pulsar el botón inferior
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Registrar visita'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Registrar visita'));
      await tester.pumpAndSettle();

      // 4. Registro de visita con código válido MUS-001
      expect(find.text('Registrar Visita'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'MUS-001');
      await tester.tap(find.text('Validar y registrar visita'));
      await flushDisk(tester);
      expect(find.text('¡Visita registrada con éxito!'), findsOneWidget);

      // Repetir el mismo día debe mostrar error comprensible
      await tester.enterText(find.byType(TextField), 'MUS-001');
      await tester.tap(find.text('Validar y registrar visita'));
      await flushDisk(tester);
      expect(find.textContaining('Ya registraste una visita'), findsOneWidget);

      // 5. Verificar visita en el Pasaporte
      Get.toNamed(AppRoutes.passport);
      await tester.pumpAndSettle();
      expect(find.text('Mi Pasaporte'), findsOneWidget);
      expect(find.text('Museo de Historia y Memoria'), findsOneWidget);

      // 6. Ir a Perfil y cerrar sesión
      Get.toNamed(AppRoutes.profile);
      await tester.pumpAndSettle();
      expect(find.text('Elena Sofía Morales'), findsOneWidget);

      await tester.ensureVisible(find.text('Cerrar sesión'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cerrar sesión'));
      await flushDisk(tester);
      expect(find.text('Bienvenido a Pasaporte Cultural'), findsOneWidget);

      // 7. Ingresar como Editor y acceder a Administración
      await tester.ensureVisible(find.text('Entrar (Editor)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Entrar (Editor)'));
      await flushDisk(tester);
      expect(find.text('Hola, Dr. Martín Rivera'), findsOneWidget);
      expect(find.text('Administración'), findsOneWidget);

      await tester.ensureVisible(find.text('Administración'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Administración'));
      await tester.pumpAndSettle();
      expect(find.text('Administración (Editor)'), findsOneWidget);
      expect(find.text('Nuevo lugar'), findsOneWidget);
    },
  );
}
