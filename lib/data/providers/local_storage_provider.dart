import 'package:hive_flutter/hive_flutter.dart';

import '../../core/app_constants.dart';
import '../../core/app_errors.dart';

/// Proveedor concreto de almacenamiento persistente basado en Hive (`hive_flutter`).
///
/// Responsabilidad exclusiva: inicializar Hive, abrir/cerrar cajas persistentes y
/// exponer operaciones CRUD crudas sobre las colecciones. No contiene reglas de negocio
/// ni decisiones de interfaz.
class LocalStorageProvider {
  bool _initialized = false;

  late Box<Map<dynamic, dynamic>> _usersBox;
  late Box<Map<dynamic, dynamic>> _placesBox;
  late Box<Map<dynamic, dynamic>> _visitsBox;
  late Box<Map<dynamic, dynamic>> _favoritesBox;
  late Box<Map<dynamic, dynamic>> _challengesBox;
  late Box<dynamic> _sessionBox;
  late Box<dynamic> _metaBox;

  bool get isInitialized => _initialized;

  /// Inicializa el almacenamiento persistente usando `Hive.initFlutter()`
  /// (compatible con Android, Windows y Web/Chrome).
  Future<void> initializeFlutter() async {
    if (_initialized) return;
    try {
      await Hive.initFlutter(AppConstants.hiveSubDirectory);
      await _openBoxes();
      _initialized = true;
    } catch (error) {
      throw StorageException(
        'No se pudo inicializar el almacenamiento local con Hive: $error',
      );
    }
  }

  /// Inicializa el almacenamiento en una ruta de disco específica
  /// (utilizado en pruebas automatizadas de persistencia real entre ejecuciones).
  Future<void> initializeAtPath(String directoryPath) async {
    if (_initialized) return;
    try {
      Hive.init(directoryPath);
      await _openBoxes();
      _initialized = true;
    } catch (error) {
      throw StorageException(
        'No se pudo inicializar Hive en "$directoryPath": $error',
      );
    }
  }

  Future<void> _openBoxes() async {
    _usersBox = await Hive.openBox<Map<dynamic, dynamic>>(
      AppConstants.usersBox,
    );
    _placesBox = await Hive.openBox<Map<dynamic, dynamic>>(
      AppConstants.placesBox,
    );
    _visitsBox = await Hive.openBox<Map<dynamic, dynamic>>(
      AppConstants.visitsBox,
    );
    _favoritesBox = await Hive.openBox<Map<dynamic, dynamic>>(
      AppConstants.favoritesBox,
    );
    _challengesBox = await Hive.openBox<Map<dynamic, dynamic>>(
      AppConstants.challengesBox,
    );
    _sessionBox = await Hive.openBox<dynamic>(AppConstants.sessionBox);
    _metaBox = await Hive.openBox<dynamic>(AppConstants.metaBox);
  }

  void _ensureReady() {
    if (!_initialized) {
      throw const StorageException(
        'El proveedor de almacenamiento local no ha sido inicializado.',
      );
    }
  }

  Box<Map<dynamic, dynamic>> _resolveCollectionBox(String boxName) {
    _ensureReady();
    switch (boxName) {
      case AppConstants.usersBox:
        return _usersBox;
      case AppConstants.placesBox:
        return _placesBox;
      case AppConstants.visitsBox:
        return _visitsBox;
      case AppConstants.favoritesBox:
        return _favoritesBox;
      case AppConstants.challengesBox:
        return _challengesBox;
      default:
        throw StorageException('Caja de colección desconocida: $boxName');
    }
  }

  /// Obtiene todos los registros de una colección.
  List<Map<dynamic, dynamic>> readAll(String boxName) {
    final box = _resolveCollectionBox(boxName);
    return box.values.toList(growable: false);
  }

  /// Obtiene un registro por su clave dentro de una colección.
  Map<dynamic, dynamic>? readByKey(String boxName, String key) {
    final box = _resolveCollectionBox(boxName);
    return box.get(key);
  }

  /// Verifica si existe una clave en una colección.
  bool containsKey(String boxName, String key) {
    final box = _resolveCollectionBox(boxName);
    return box.containsKey(key);
  }

  /// Guarda o actualiza un registro en almacenamiento persistente.
  Future<void> write(
    String boxName,
    String key,
    Map<String, dynamic> value,
  ) async {
    final box = _resolveCollectionBox(boxName);
    await box.put(key, value);
  }

  /// Guarda múltiples registros en lote.
  Future<void> writeAll(
    String boxName,
    Map<String, Map<String, dynamic>> entries,
  ) async {
    final box = _resolveCollectionBox(boxName);
    await box.putAll(entries);
  }

  /// Elimina un registro por su clave.
  Future<void> delete(String boxName, String key) async {
    final box = _resolveCollectionBox(boxName);
    await box.delete(key);
  }

  // --- Operaciones de sesión ---

  String? readActiveUserId() {
    _ensureReady();
    final value = _sessionBox.get(AppConstants.activeUserIdKey);
    return value?.toString();
  }

  Future<void> writeActiveUserId(String userId) async {
    _ensureReady();
    await _sessionBox.put(AppConstants.activeUserIdKey, userId);
  }

  Future<void> clearActiveUserId() async {
    _ensureReady();
    await _sessionBox.delete(AppConstants.activeUserIdKey);
  }

  // --- Operaciones de metadatos (semilla inicial) ---

  int readSeededVersion() {
    _ensureReady();
    final value = _metaBox.get(AppConstants.seededVersionKey);
    return value is int ? value : 0;
  }

  Future<void> writeSeededVersion(int version) async {
    _ensureReady();
    await _metaBox.put(AppConstants.seededVersionKey, version);
  }

  /// Cierra todas las cajas abiertas (útil al finalizar o probar reinicios reales).
  Future<void> close() async {
    if (!_initialized) return;
    await Hive.close();
    _initialized = false;
  }
}
