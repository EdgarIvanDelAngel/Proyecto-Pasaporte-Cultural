import '../../core/cultural_category.dart';
import '../../core/validators.dart';

/// Entidad Lugar del modelo de datos.
class PlaceModel {
  final String id;
  final String name;
  final CulturalCategory category;
  final String municipality;
  final String address;
  final String description;
  final String schedule;
  final String imageResource;
  final String registrationCode;
  final bool isActive;

  const PlaceModel({
    required this.id,
    required this.name,
    required this.category,
    required this.municipality,
    required this.address,
    required this.description,
    required this.schedule,
    required this.imageResource,
    required this.registrationCode,
    this.isActive = true,
  });

  PlaceModel copyWith({
    String? id,
    String? name,
    CulturalCategory? category,
    String? municipality,
    String? address,
    String? description,
    String? schedule,
    String? imageResource,
    String? registrationCode,
    bool? isActive,
  }) {
    return PlaceModel(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      municipality: municipality ?? this.municipality,
      address: address ?? this.address,
      description: description ?? this.description,
      schedule: schedule ?? this.schedule,
      imageResource: imageResource ?? this.imageResource,
      registrationCode: registrationCode ?? this.registrationCode,
      isActive: isActive ?? this.isActive,
    );
  }

  /// Comprueba si [candidateCode] coincide con el código único del lugar.
  bool matchesCode(String candidateCode) {
    return Validators.normalizeCode(registrationCode) ==
        Validators.normalizeCode(candidateCode);
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
    'id': id,
    'name': name,
    'category': category.key,
    'municipality': municipality,
    'address': address,
    'description': description,
    'schedule': schedule,
    'imageResource': imageResource,
    'registrationCode': Validators.normalizeCode(registrationCode),
    'isActive': isActive,
  };

  factory PlaceModel.fromMap(Map<dynamic, dynamic> map) {
    return PlaceModel(
      id: map['id'].toString(),
      name: map['name'].toString(),
      category: CulturalCategory.fromKey(map['category'].toString()),
      municipality: map['municipality'].toString(),
      address: map['address'].toString(),
      description: map['description'].toString(),
      schedule: map['schedule'].toString(),
      imageResource: map['imageResource']?.toString() ?? 'default',
      registrationCode: Validators.normalizeCode(
        map['registrationCode'].toString(),
      ),
      isActive: map['isActive'] as bool? ?? true,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PlaceModel &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          category == other.category &&
          municipality == other.municipality &&
          address == other.address &&
          description == other.description &&
          schedule == other.schedule &&
          imageResource == other.imageResource &&
          registrationCode == other.registrationCode &&
          isActive == other.isActive;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    category,
    municipality,
    address,
    description,
    schedule,
    imageResource,
    registrationCode,
    isActive,
  );
}
