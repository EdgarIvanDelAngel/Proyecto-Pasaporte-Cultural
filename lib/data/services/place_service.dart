import '../../core/app_errors.dart';
import '../../core/cultural_category.dart';
import '../../core/validators.dart';
import '../models/place_model.dart';
import '../models/user_model.dart';
import '../repositories/place_repository.dart';
import 'authorization_service.dart';

/// Datos de entrada validados para crear o editar un lugar cultural.
class PlaceInput {
  final String? id;
  final String name;
  final CulturalCategory category;
  final String municipality;
  final String address;
  final String description;
  final String schedule;
  final String imageResource;
  final String registrationCode;
  final bool isActive;

  const PlaceInput({
    this.id,
    required this.name,
    required this.category,
    required this.municipality,
    required this.address,
    required this.description,
    required this.schedule,
    this.imageResource = 'museum_classic',
    required this.registrationCode,
    this.isActive = true,
  });
}

/// Servicio de dominio para gestión y consulta de espacios culturales.
class PlaceService {
  final PlaceRepository _placeRepository;
  final AuthorizationService _authorizationService;

  PlaceService({
    required this._placeRepository,
    required this._authorizationService,
  });

  /// Operación obligatoria: `Lugares.buscar(texto, categoría, municipio) -> lugares activos`.
  List<PlaceModel> buscar({
    String texto = '',
    CulturalCategory? categoria,
    String? municipio,
  }) {
    final normalizedText = texto.trim().toLowerCase();
    final normalizedMunicipality = municipio?.trim().toLowerCase() ?? '';

    return _placeRepository
        .getAll()
        .where((place) {
          if (!place.isActive) return false;
          if (categoria != null && place.category != categoria) return false;
          if (normalizedMunicipality.isNotEmpty &&
              place.municipality.toLowerCase() != normalizedMunicipality) {
            return false;
          }
          if (normalizedText.isNotEmpty &&
              !place.name.toLowerCase().contains(normalizedText)) {
            return false;
          }
          return true;
        })
        .toList(growable: false);
  }

  /// Devuelve los municipios únicos disponibles en lugares activos.
  List<String> listarMunicipiosActivos() {
    final municipalities = _placeRepository
        .getAll()
        .where((place) => place.isActive)
        .map((place) => place.municipality)
        .toSet()
        .toList();
    municipalities.sort();
    return List<String>.unmodifiable(municipalities);
  }

  /// Lista todos los lugares (activos e inactivos) para el panel del editor.
  List<PlaceModel> listarTodosParaAdmin(UserModel? usuarioEditor) {
    _authorizationService.requireEditor(usuarioEditor);
    return _placeRepository.getAll();
  }

  /// Operación obligatoria: `Lugares.obtener(id) -> lugar o no encontrado`.
  PlaceModel obtener(String id) {
    final place = _placeRepository.getById(id);
    if (place == null) {
      throw NotFoundException(
        'No se encontró el lugar con identificador "$id".',
      );
    }
    return place;
  }

  /// Busca un lugar por id devolviendo `null` si no existe (útil en vistas de historial).
  PlaceModel? obtenerOpcional(String id) => _placeRepository.getById(id);

  /// Operación obligatoria: `Lugares.guardar(datos, usuarioEditor) -> lugar o error de validación/permiso`.
  Future<PlaceModel> guardar(PlaceInput datos, UserModel? usuarioEditor) async {
    _authorizationService.requireEditor(usuarioEditor);

    final errors = <String, String>{};
    final nameErr = Validators.requiredText(
      datos.name,
      fieldLabel: 'El nombre',
    );
    if (nameErr != null) errors['name'] = nameErr;

    final municipalityErr = Validators.requiredText(
      datos.municipality,
      fieldLabel: 'El municipio',
    );
    if (municipalityErr != null) errors['municipality'] = municipalityErr;

    final addressErr = Validators.requiredText(
      datos.address,
      fieldLabel: 'La dirección',
      minLength: 4,
    );
    if (addressErr != null) errors['address'] = addressErr;

    final descErr = Validators.requiredText(
      datos.description,
      fieldLabel: 'La descripción',
      minLength: 8,
    );
    if (descErr != null) errors['description'] = descErr;

    final scheduleErr = Validators.requiredText(
      datos.schedule,
      fieldLabel: 'El horario',
      minLength: 4,
    );
    if (scheduleErr != null) errors['schedule'] = scheduleErr;

    final codeErr = Validators.registrationCode(datos.registrationCode);
    if (codeErr != null) errors['registrationCode'] = codeErr;

    final normalizedCode = Validators.normalizeCode(datos.registrationCode);
    final existingId = datos.id?.trim();

    if (codeErr == null) {
      final placeWithSameCode = _placeRepository.getByCode(normalizedCode);
      if (placeWithSameCode != null && placeWithSameCode.id != existingId) {
        errors['registrationCode'] =
            'El código "$normalizedCode" ya pertenece a otro lugar.';
      }
    }

    if (errors.isNotEmpty) {
      throw ValidationException(
        'Revisa los campos obligatorios antes de guardar el lugar.',
        fieldErrors: errors,
      );
    }

    final resolvedId = (existingId != null && existingId.isNotEmpty)
        ? existingId
        : 'plc_${DateTime.now().microsecondsSinceEpoch}';

    final place = PlaceModel(
      id: resolvedId,
      name: datos.name.trim(),
      category: datos.category,
      municipality: datos.municipality.trim(),
      address: datos.address.trim(),
      description: datos.description.trim(),
      schedule: datos.schedule.trim(),
      imageResource: datos.imageResource.trim().isEmpty
          ? 'museum_classic'
          : datos.imageResource.trim(),
      registrationCode: normalizedCode,
      isActive: datos.isActive,
    );

    await _placeRepository.save(place);
    return place;
  }

  /// Operación obligatoria: `Lugares.desactivar(id, usuarioEditor) -> resultado`.
  ///
  /// Desactiva el lugar para el catálogo y nuevas visitas, conservando intactas
  /// todas las visitas ya registradas en el historial.
  Future<PlaceModel> desactivar(String id, UserModel? usuarioEditor) async {
    _authorizationService.requireEditor(usuarioEditor);
    final existing = obtener(id);
    if (!existing.isActive) {
      return existing;
    }
    final updated = existing.copyWith(isActive: false);
    await _placeRepository.save(updated);
    return updated;
  }

  /// Permite al editor reactivar un lugar desactivado previamente.
  Future<PlaceModel> activar(String id, UserModel? usuarioEditor) async {
    _authorizationService.requireEditor(usuarioEditor);
    final existing = obtener(id);
    if (existing.isActive) {
      return existing;
    }
    final updated = existing.copyWith(isActive: true);
    await _placeRepository.save(updated);
    return updated;
  }
}
