import '../../core/app_constants.dart';
import '../../core/cultural_category.dart';
import '../../core/date_helper.dart';
import '../models/challenge_model.dart';
import '../models/place_model.dart';
import '../models/user_model.dart';
import '../providers/local_storage_provider.dart';
import '../repositories/challenge_repository.dart';
import '../repositories/place_repository.dart';
import '../repositories/user_repository.dart';

/// Fábrica de datos iniciales de demostración y objetos de prueba.
///
/// La carga inicial es reproducible y estrictamente idempotente: solo inserta
/// los registros iniciales cuando el almacenamiento aún no ha sido sembrado,
/// sin sobrescribir favoritos, visitas ni modificaciones del editor en reinicios.
class DemoSeedFactory {
  final LocalStorageProvider _storage;
  final UserRepository _userRepository;
  final PlaceRepository _placeRepository;
  final ChallengeRepository _challengeRepository;
  final Clock _clock;

  DemoSeedFactory({
    required this._storage,
    required this._userRepository,
    required this._placeRepository,
    required this._challengeRepository,
    this._clock = DateTime.now,
  });

  static const String visitorUserId = 'usr_visitante_01';
  static const String editorUserId = 'usr_editor_01';

  /// Ejecuta la carga inicial únicamente si el almacenamiento está sin inicializar.
  Future<bool> seedIfNeeded() async {
    final currentVersion = _storage.readSeededVersion();
    final hasUsers = _userRepository.getAll().isNotEmpty;
    final hasPlaces = _placeRepository.getAll().isNotEmpty;

    if (currentVersion >= AppConstants.currentSeedVersion &&
        hasUsers &&
        hasPlaces) {
      return false;
    }

    if (!hasUsers) {
      await _userRepository.saveAll(demoUsers());
    }
    if (!hasPlaces) {
      await _placeRepository.saveAll(demoPlaces());
    }
    if (_challengeRepository.getAll().isEmpty) {
      await _challengeRepository.saveAll(
        demoChallenges(referenceDate: _clock()),
      );
    }

    await _storage.writeSeededVersion(AppConstants.currentSeedVersion);
    return true;
  }

  /// Usuarios de demostración: un perfil visitante y un perfil editor.
  static List<UserModel> demoUsers() => const <UserModel>[
    UserModel(
      id: visitorUserId,
      name: 'Elena Sofía Morales',
      accessCredential: 'visitante@pasaporte.cultura',
      role: UserRole.visitante,
    ),
    UserModel(
      id: editorUserId,
      name: 'Dr. Martín Rivera',
      accessCredential: 'editor@pasaporte.cultura',
      role: UserRole.editor,
    ),
  ];

  /// 12 espacios culturales repartidos equitativamente entre las 3 categorías.
  static List<PlaceModel> demoPlaces() => const <PlaceModel>[
    // --- MUSEOS (4) ---
    PlaceModel(
      id: 'plc_mus_01',
      name: 'Museo de Historia y Memoria',
      category: CulturalCategory.museo,
      municipality: 'Centro',
      address: 'Av. Independencia 140, Col. Centro',
      description: 'Recorrido cronológico por el patrimonio arquitectónico, mapas antiguos y piezas históricas de la ciudad.',
      schedule: 'Mar a Dom · 10:00 – 18:00',
      imageResource: 'museum_classic',
      registrationCode: 'MUS-001',
      isActive: true,
    ),
    PlaceModel(
      id: 'plc_mus_02',
      name: 'Museo Nacional de Arte Moderno',
      category: CulturalCategory.museo,
      municipality: 'Chapultepec',
      address: 'Calz. del Bosque 220, Chapultepec',
      description: 'Colección permanente de pintura, escultura y fotografía del siglo XX junto con exposiciones temporales.',
      schedule: 'Mar a Dom · 10:15 – 17:45',
      imageResource: 'museum_modern',
      registrationCode: 'MUS-002',
      isActive: true,
    ),
    PlaceModel(
      id: 'plc_mus_03',
      name: 'Museo Casa de los Cronistas',
      category: CulturalCategory.museo,
      municipality: 'Coyoacán',
      address: 'Calle Allende 58, Villa Coyoacán',
      description: 'Casona restaurada dedicada a la literatura urbana, imprenta tradicional y archivos fotográficos.',
      schedule: 'Mié a Dom · 11:00 – 18:30',
      imageResource: 'museum_house',
      registrationCode: 'MUS-003',
      isActive: true,
    ),
    PlaceModel(
      id: 'plc_mus_04',
      name: 'Museo de Arte Popular Regional',
      category: CulturalCategory.museo,
      municipality: 'San Ángel',
      address: 'Plaza del Carmen 12, San Ángel',
      description: 'Exhibición de textiles, cerámica, cartonería y oficios artesanales vivos de distintas regiones.',
      schedule: 'Mar a Dom · 10:00 – 18:00',
      imageResource: 'museum_folk',
      registrationCode: 'MUS-004',
      isActive: true,
    ),

    // --- GALERÍAS (4) ---
    PlaceModel(
      id: 'plc_gal_01',
      name: 'Galería Luz del Sur',
      category: CulturalCategory.galeria,
      municipality: 'Coyoacán',
      address: 'Av. Francisco Sosa 95, Coyoacán',
      description: 'Espacio independiente enfocado en grabado contemporáneo, acuarela y artistas emergentes.',
      schedule: 'Lun a Sáb · 11:00 – 19:00',
      imageResource: 'gallery_light',
      registrationCode: 'GAL-001',
      isActive: true,
    ),
    PlaceModel(
      id: 'plc_gal_02',
      name: 'Galería Trazo Urbano',
      category: CulturalCategory.galeria,
      municipality: 'Centro',
      address: 'Calle Bolívar 74, Col. Centro',
      description: 'Muestras curatoriales de ilustración editorial, serigrafía y diseño gráfico latinoamericano.',
      schedule: 'Mar a Sáb · 12:00 – 20:00',
      imageResource: 'gallery_urban',
      registrationCode: 'GAL-002',
      isActive: true,
    ),
    PlaceModel(
      id: 'plc_gal_03',
      name: 'Galería Jardín de Esculturas',
      category: CulturalCategory.galeria,
      municipality: 'San Ángel',
      address: 'Av. de la Paz 33, San Ángel',
      description: 'Patio escultórico al aire libre y salas de cerámica contemporánea con visitas comentadas.',
      schedule: 'Mar a Dom · 10:30 – 18:00',
      imageResource: 'gallery_sculpture',
      registrationCode: 'GAL-003',
      isActive: true,
    ),
    PlaceModel(
      id: 'plc_gal_04',
      name: 'Galería Mirador Fotográfico',
      category: CulturalCategory.galeria,
      municipality: 'Chapultepec',
      address: 'Paseo de los Cedros 18, Chapultepec',
      description: 'Fotografía documental, fotolibros y ciclos mensuales sobre paisaje y vida cotidiana.',
      schedule: 'Mié a Dom · 11:00 – 19:00',
      imageResource: 'gallery_photo',
      registrationCode: 'GAL-004',
      isActive: true,
    ),

    // --- CENTROS CULTURALES (4) ---
    PlaceModel(
      id: 'plc_cen_01',
      name: 'Centro Cultural El Claustro',
      category: CulturalCategory.centroCultural,
      municipality: 'Centro',
      address: 'Calle Donceles 115, Col. Centro',
      description: 'Antiguo recinto universitario con ciclos de cine, recitales acústicos y talleres de lectura.',
      schedule: 'Lun a Dom · 09:00 – 20:00',
      imageResource: 'center_cloister',
      registrationCode: 'CEN-001',
      isActive: true,
    ),
    PlaceModel(
      id: 'plc_cen_02',
      name: 'Centro Cultural Casa del Árbol',
      category: CulturalCategory.centroCultural,
      municipality: 'Coyoacán',
      address: 'Av. Miguel Ángel de Quevedo 310, Coyoacán',
      description: 'Foro comunitario con teatro de cámara, biblioteca abierta y programación infantil de fin de semana.',
      schedule: 'Mar a Dom · 09:30 – 19:30',
      imageResource: 'center_tree',
      registrationCode: 'CEN-002',
      isActive: true,
    ),
    PlaceModel(
      id: 'plc_cen_03',
      name: 'Centro Cultural Estación del Bosque',
      category: CulturalCategory.centroCultural,
      municipality: 'Chapultepec',
      address: 'Av. Constituyentes 88, Chapultepec',
      description: 'Pabellón multidisciplinario para danza, encuentros editoriales y laboratorios sonoros.',
      schedule: 'Mar a Dom · 10:00 – 20:00',
      imageResource: 'center_forest',
      registrationCode: 'CEN-003',
      isActive: true,
    ),
    PlaceModel(
      id: 'plc_cen_04',
      name: 'Centro Cultural Patio de San Ángel',
      category: CulturalCategory.centroCultural,
      municipality: 'San Ángel',
      address: 'Calle Reyna 46, San Ángel',
      description: 'Talleres de música tradicional, conversatorios de historia local y ferias del libro.',
      schedule: 'Lun a Sáb · 10:00 – 19:00',
      imageResource: 'center_patio',
      registrationCode: 'CEN-004',
      isActive: true,
    ),
  ];

  /// Retos iniciales: 3 activos vigentes durante la demostración y 1 finalizado histórico.
  static List<ChallengeModel> demoChallenges({DateTime? referenceDate}) {
    final now = DateHelper.normalizeLocalDate(referenceDate ?? DateTime.now());
    final currentYear = now.year;

    return <ChallengeModel>[
      ChallengeModel(
        id: 'chg_mus_01',
        title: 'Ruta de los Museos',
        description: 'Conoce tres museos distintos de la ciudad durante esta temporada cultural.',
        category: CulturalCategory.museo,
        goal: 3,
        startDate: DateTime(currentYear, 1, 1),
        endDate: DateTime(currentYear, 12, 31),
        isActive: true,
      ),
      ChallengeModel(
        id: 'chg_gal_01',
        title: 'Miradas en Galería',
        description: 'Explora dos galerías distintas para descubrir arte contemporáneo y fotografía.',
        category: CulturalCategory.galeria,
        goal: 2,
        startDate: DateTime(currentYear, 1, 1),
        endDate: DateTime(currentYear, 12, 31),
        isActive: true,
      ),
      ChallengeModel(
        id: 'chg_cen_01',
        title: 'Vida en Centros Culturales',
        description: 'Visita dos centros culturales distintos y suma sellos a tu pasaporte.',
        category: CulturalCategory.centroCultural,
        goal: 2,
        startDate: DateTime(currentYear, 1, 1),
        endDate: DateTime(currentYear, 12, 31),
        isActive: true,
      ),
      ChallengeModel(
        id: 'chg_hist_01',
        title: 'Edición Especial: Museos del Año Anterior',
        description: 'Reto histórico concluido para demostrar el listado de retos finalizados.',
        category: CulturalCategory.museo,
        goal: 2,
        startDate: DateTime(currentYear - 1, 1, 1),
        endDate: DateTime(currentYear - 1, 12, 31),
        isActive: true,
      ),
    ];
  }
}
