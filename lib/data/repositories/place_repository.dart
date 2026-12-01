import '../../core/app_constants.dart';
import '../../core/validators.dart';
import '../models/place_model.dart';
import '../providers/local_storage_provider.dart';

/// Repositorio de espacios culturales.
class PlaceRepository {
  final LocalStorageProvider _storage;

  PlaceRepository(this._storage);

  List<PlaceModel> getAll() {
    final places = _storage
        .readAll(AppConstants.placesBox)
        .map(PlaceModel.fromMap)
        .toList();
    places.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return List<PlaceModel>.unmodifiable(places);
  }

  PlaceModel? getById(String id) {
    final map = _storage.readByKey(AppConstants.placesBox, id.trim());
    return map == null ? null : PlaceModel.fromMap(map);
  }

  PlaceModel? getByCode(String code) {
    final normalized = Validators.normalizeCode(code);
    for (final place in getAll()) {
      if (Validators.normalizeCode(place.registrationCode) == normalized) {
        return place;
      }
    }
    return null;
  }

  Future<void> save(PlaceModel place) async {
    await _storage.write(AppConstants.placesBox, place.id, place.toMap());
  }

  Future<void> saveAll(List<PlaceModel> places) async {
    final entries = <String, Map<String, dynamic>>{
      for (final place in places) place.id: place.toMap(),
    };
    await _storage.writeAll(AppConstants.placesBox, entries);
  }
}
