/// Entidad Favorito del modelo de datos.
///
/// La pareja `(userId, placeId)` es única.
class FavoriteModel {
  final String userId;
  final String placeId;
  final DateTime createdAt;

  const FavoriteModel({
    required this.userId,
    required this.placeId,
    required this.createdAt,
  });

  /// Clave compuesta única por usuario y lugar.
  String get compositeKey => buildKey(userId, placeId);

  static String buildKey(String userId, String placeId) =>
      '${userId.trim()}__${placeId.trim()}';

  Map<String, dynamic> toMap() => <String, dynamic>{
    'userId': userId,
    'placeId': placeId,
    'createdAt': createdAt.toIso8601String(),
  };

  factory FavoriteModel.fromMap(Map<dynamic, dynamic> map) {
    return FavoriteModel(
      userId: map['userId'].toString(),
      placeId: map['placeId'].toString(),
      createdAt: DateTime.parse(map['createdAt'].toString()),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FavoriteModel &&
          runtimeType == other.runtimeType &&
          userId == other.userId &&
          placeId == other.placeId;

  @override
  int get hashCode => Object.hash(userId, placeId);
}
