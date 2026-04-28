class AppUser {
  final int? id;
  final String nom;
  final String prenom;
  final String telephone;
  final String email;
  final String role;
  final String? wilaya;
  final String? agence;
  final String? photoPath;
  final String password;
  final DateTime createdAt;

  AppUser({
    this.id,
    required this.nom,
    required this.prenom,
    required this.telephone,
    required this.email,
    required this.role,
    this.wilaya,
    this.agence,
    this.photoPath,
    required this.password,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  String get fullName => '$nom $prenom'.trim();
  String get initials {
    final parts = fullName.split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return fullName.isNotEmpty ? fullName[0].toUpperCase() : 'U';
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'nom': nom,
        'prenom': prenom,
        'telephone': telephone,
        'email': email,
        'role': role,
        'wilaya': wilaya,
        'agence': agence,
        'photoPath': photoPath,
        'password': password,
        'createdAt': createdAt.toIso8601String(),
      };

  factory AppUser.fromMap(Map<String, dynamic> m) => AppUser(
        id: m['id'],
        nom: m['nom'] ?? '',
        prenom: m['prenom'] ?? '',
        telephone: m['telephone'] ?? '',
        email: m['email'] ?? '',
        role: m['role'] ?? 'Inspecteur',
        wilaya: m['wilaya'],
        agence: m['agence'],
        photoPath: m['photoPath'],
        password: m['password'] ?? '',
        createdAt: m['createdAt'] != null ? DateTime.parse(m['createdAt']) : DateTime.now(),
      );

  AppUser copyWith({
    int? id,
    String? nom,
    String? prenom,
    String? telephone,
    String? email,
    String? role,
    String? wilaya,
    String? agence,
    String? photoPath,
    String? password,
  }) => AppUser(
        id: id ?? this.id,
        nom: nom ?? this.nom,
        prenom: prenom ?? this.prenom,
        telephone: telephone ?? this.telephone,
        email: email ?? this.email,
        role: role ?? this.role,
        wilaya: wilaya ?? this.wilaya,
        agence: agence ?? this.agence,
        photoPath: photoPath ?? this.photoPath,
        password: password ?? this.password,
        createdAt: createdAt,
      );
}

const List<String> userRoles = [
  'Inspecteur',
  'Inspecteur Principal',
  'Responsable Logistique',
  'Superviseur',
  'Administrateur',
];
