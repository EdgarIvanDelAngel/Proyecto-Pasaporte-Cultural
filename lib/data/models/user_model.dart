/// Roles admitidos en Pasaporte Cultural.
enum UserRole {
  visitante(key: 'visitante', label: 'Visitante'),
  editor(key: 'editor', label: 'Editor');

  final String key;
  final String label;

  const UserRole({required this.key, required this.label});

  bool get isEditor => this == UserRole.editor;
  bool get isVisitor => this == UserRole.visitante;

  static UserRole fromKey(String rawKey) {
    final normalized = rawKey.trim().toLowerCase();
    for (final role in UserRole.values) {
      if (role.key == normalized) return role;
    }
    throw ArgumentError('Rol de usuario no reconocido: "$rawKey".');
  }
}

/// Entidad Usuario del modelo de datos.
class UserModel {
  final String id;
  final String name;
  final String accessCredential;
  final UserRole role;

  const UserModel({
    required this.id,
    required this.name,
    required this.accessCredential,
    required this.role,
  });

  bool get isEditor => role.isEditor;
  bool get isVisitor => role.isVisitor;

  Map<String, dynamic> toMap() => <String, dynamic>{
    'id': id,
    'name': name,
    'accessCredential': accessCredential,
    'role': role.key,
  };

  factory UserModel.fromMap(Map<dynamic, dynamic> map) {
    return UserModel(
      id: map['id'].toString(),
      name: map['name'].toString(),
      accessCredential: map['accessCredential'].toString(),
      role: UserRole.fromKey(map['role'].toString()),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserModel &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          accessCredential == other.accessCredential &&
          role == other.role;

  @override
  int get hashCode => Object.hash(id, name, accessCredential, role);
}
