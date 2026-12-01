import '../../core/cultural_category.dart';
import '../../core/date_helper.dart';

/// Entidad Reto del modelo de datos.
///
/// El avance nunca se almacena en esta entidad; siempre se calcula dinámicamente
/// a partir de las visitas reales del usuario.
class ChallengeModel {
  final String id;
  final String title;
  final String description;
  final CulturalCategory category;
  final int goal;
  final DateTime startDate;
  final DateTime endDate;
  final bool isActive;

  const ChallengeModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.goal,
    required this.startDate,
    required this.endDate,
    this.isActive = true,
  });

  /// Determina si el reto está vigente/activo en la fecha [referenceDate].
  bool isCurrentlyActive(DateTime referenceDate) {
    if (!isActive) return false;
    final day = DateHelper.normalizeLocalDate(referenceDate);
    final end = DateHelper.normalizeLocalDate(endDate);
    return !day.isAfter(end);
  }

  /// Determina si el reto se considera finalizado respecto a [referenceDate].
  bool isFinished(DateTime referenceDate) => !isCurrentlyActive(referenceDate);

  ChallengeModel copyWith({
    String? id,
    String? title,
    String? description,
    CulturalCategory? category,
    int? goal,
    DateTime? startDate,
    DateTime? endDate,
    bool? isActive,
  }) {
    return ChallengeModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      goal: goal ?? this.goal,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
    'id': id,
    'title': title,
    'description': description,
    'category': category.key,
    'goal': goal,
    'startDate': DateHelper.normalizeLocalDate(startDate).toIso8601String(),
    'endDate': DateHelper.normalizeLocalDate(endDate).toIso8601String(),
    'isActive': isActive,
  };

  factory ChallengeModel.fromMap(Map<dynamic, dynamic> map) {
    return ChallengeModel(
      id: map['id'].toString(),
      title: map['title'].toString(),
      description: map['description'].toString(),
      category: CulturalCategory.fromKey(map['category'].toString()),
      goal: (map['goal'] as num).toInt(),
      startDate: DateTime.parse(map['startDate'].toString()),
      endDate: DateTime.parse(map['endDate'].toString()),
      isActive: map['isActive'] as bool? ?? true,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChallengeModel &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          description == other.description &&
          category == other.category &&
          goal == other.goal &&
          startDate == other.startDate &&
          endDate == other.endDate &&
          isActive == other.isActive;

  @override
  int get hashCode => Object.hash(
    id,
    title,
    description,
    category,
    goal,
    startDate,
    endDate,
    isActive,
  );
}

/// Resultado calculado del progreso de un usuario en un reto específico.
class ChallengeProgress {
  final ChallengeModel challenge;

  /// Cantidad de lugares distintos visitados (acotado a `challenge.goal`).
  final int progress;

  /// Cantidad real sin acotar de lugares distintos visitados dentro del periodo.
  final int totalDistinctVisited;

  const ChallengeProgress({
    required this.challenge,
    required this.progress,
    required this.totalDistinctVisited,
  });

  int get goal => challenge.goal;
  bool get isCompleted => progress >= goal;
  double get ratio => goal <= 0 ? 0.0 : (progress / goal).clamp(0.0, 1.0);
  int get percentage => (ratio * 100).round();

  String statusLabel(DateTime referenceDate) {
    if (isCompleted) return 'Completado';
    if (challenge.isFinished(referenceDate)) return 'Finalizado';
    return 'En progreso';
  }
}
