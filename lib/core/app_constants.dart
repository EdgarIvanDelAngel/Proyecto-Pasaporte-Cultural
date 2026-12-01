/// Constantes globales de configuración y nombres de cajas Hive.
class AppConstants {
  AppConstants._();

  static const String appName = 'Pasaporte Cultural';

  /// Subcarpeta dedicada para el almacenamiento Hive en disco.
  static const String hiveSubDirectory = 'pasaporte_cultural_db';

  // Nombres de cajas persistentes en Hive.
  static const String usersBox = 'pc_users';
  static const String placesBox = 'pc_places';
  static const String visitsBox = 'pc_visits';
  static const String favoritesBox = 'pc_favorites';
  static const String challengesBox = 'pc_challenges';
  static const String sessionBox = 'pc_session';
  static const String metaBox = 'pc_meta';

  // Claves internas de sesión y metadatos.
  static const String activeUserIdKey = 'active_user_id';
  static const String seededVersionKey = 'seeded_version';
  static const int currentSeedVersion = 1;
}
