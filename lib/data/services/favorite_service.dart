import '../../core/app_errors.dart';
import '../../core/date_helper.dart';
import '../models/favorite_model.dart';
import '../models/place_model.dart';
import '../models/user_model.dart';
import '../repositories/favorite_repository.dart';
import '../repositories/place_repository.dart';
import 'authorization_service.dart';

/// Servicio de dominio para la lista personal de favoritos.
class FavoriteService {
  final FavoriteRepository _favoriteRepository;
  final PlaceRepository _placeRepository;
  final AuthorizationService _authorizationService;
  final Clock _clock;

  FavoriteService({
    required this._favoriteRepository,
    required this._placeRepository,
    required this._authorizationService,
    this._clock = DateTime.now,
  });

  /// Operación obligatoria: `Favoritos.establecer(usuario, lugar, sí/no) -> resultado`.
  ///
  /// Regla 4: marcar dos veces el mismo lugar no crea duplicados; quitarlo elimina la relación.
  Future<bool> establecer(
    UserModel? usuario,
    String lugarId,
    bool esFavorito,
  ) async {
    final actor = _authorizationService.requireAuthenticated(usuario);
    final place = _placeRepository.getById(lugarId);
    if (place == null) {
      throw NotFoundException(
        'No se encontró el lugar seleccionado para actualizar favoritos.',
      );
    }

    if (esFavorito) {
      if (!_favoriteRepository.exists(actor.id, place.id)) {
        await _favoriteRepository.save(
          FavoriteModel(
            userId: actor.id,
            placeId: place.id,
            createdAt: _clock(),
          ),
        );
      }
      return true;
    } else {
      await _favoriteRepository.delete(actor.id, place.id);
      return false;
    }
  }

  /// Operación obligatoria: `Favoritos.listar(usuario) -> lugares favoritos`.
  List<PlaceModel> listar(UserModel? usuario) {
    final actor = _authorizationService.requireAuthenticated(usuario);
    final favorites = _favoriteRepository.getByUser(actor.id);
    final result = <PlaceModel>[];
    for (final fav in favorites) {
      final place = _placeRepository.getById(fav.placeId);
      if (place != null) {
        result.add(place);
      }
    }
    return List<PlaceModel>.unmodifiable(result);
  }

  /// Verifica si el lugar está marcado como favorito por el usuario.
  bool esFavorito(UserModel? usuario, String lugarId) {
    if (usuario == null) return false;
    return _favoriteRepository.exists(usuario.id, lugarId);
  }

  /// Devuelve el total de lugares favoritos del usuario.
  int contar(UserModel? usuario) => listar(usuario).length;
}
