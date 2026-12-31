/// Immutable representation of a Volentra user stored locally as JSON.
///
/// Passwords and hashes are intentionally excluded from this model so active
/// session objects never carry credential material.
class UserModel {
  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.createdAt,
    this.role = 'volunteer',
  });

  final String id;
  final String name;
  final String email;
  final DateTime createdAt;
  final String role;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'email': email,
      'createdAt': createdAt.toUtc().toIso8601String(),
      'role': role,
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];
    final email = json['email'];
    final createdAtRaw = json['createdAt'];
    final role = json['role'];

    if (id is! String ||
        name is! String ||
        email is! String ||
        createdAtRaw is! String) {
      throw const FormatException('Invalid UserModel JSON payload.');
    }

    return UserModel(
      id: id,
      name: name,
      email: email,
      createdAt: DateTime.parse(createdAtRaw).toUtc(),
      role: role is String && role.isNotEmpty ? role : 'volunteer',
    );
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    DateTime? createdAt,
    String? role,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      createdAt: createdAt ?? this.createdAt,
      role: role ?? this.role,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserModel &&
        other.id == id &&
        other.name == name &&
        other.email == email &&
        other.createdAt == createdAt &&
        other.role == role;
  }

  @override
  int get hashCode => Object.hash(id, name, email, createdAt, role);
}
