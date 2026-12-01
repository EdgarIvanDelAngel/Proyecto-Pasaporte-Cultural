/// Entidad Visita del modelo de datos.
class VisitModel {
  final String id;
  final String userId;
  final String placeId;
  final DateTime visitedAt;

  const VisitModel({
    required this.id,
    required this.userId,
    required this.placeId,
    required this.visitedAt,
  });

  Map<String, dynamic> toMap() => <String, dynamic>{
    'id': id,
    'userId': userId,
    'placeId': placeId,
    'visitedAt': visitedAt.toIso8601String(),
  };

  factory VisitModel.fromMap(Map<dynamic, dynamic> map) {
    return VisitModel(
      id: map['id'].toString(),
      userId: map['userId'].toString(),
      placeId: map['placeId'].toString(),
      visitedAt: DateTime.parse(map['visitedAt'].toString()),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VisitModel &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          userId == other.userId &&
          placeId == other.placeId &&
          visitedAt == other.visitedAt;

  @override
  int get hashCode => Object.hash(id, userId, placeId, visitedAt);
}
