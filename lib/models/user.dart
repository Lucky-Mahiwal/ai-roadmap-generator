import 'dart:convert';

class AppUser {
  final String id;
  final String name;
  final String email;
  final String passwordHash; // SHA-256 hash, never stored plaintext
  final DateTime createdAt;

  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'email': email,
    'passwordHash': passwordHash,
    'createdAt': createdAt.toIso8601String(),
  };

  factory AppUser.fromMap(Map<String, dynamic> map) => AppUser(
    id: map['id'] as String,
    name: map['name'] as String,
    email: map['email'] as String,
    passwordHash: map['passwordHash'] as String,
    createdAt: DateTime.parse(map['createdAt'] as String),
  );

  String toJson() => json.encode(toMap());
  factory AppUser.fromJson(String source) =>
      AppUser.fromMap(json.decode(source) as Map<String, dynamic>);

  AppUser copyWith({String? name, String? email}) => AppUser(
    id: id,
    name: name ?? this.name,
    email: email ?? this.email,
    passwordHash: passwordHash,
    createdAt: createdAt,
  );
}
