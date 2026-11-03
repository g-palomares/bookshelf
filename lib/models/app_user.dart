class AppUser {
  final String id;
  final String nome;
  final String username;
  final String email;
  final String bio;

  const AppUser({
    required this.id,
    required this.nome,
    required this.username,
    required this.email,
    this.bio = '',
  });

  AppUser copyWith({String? nome, String? username, String? bio}) {
    return AppUser(
      id: id,
      nome: nome ?? this.nome,
      username: username ?? this.username,
      email: email,
      bio: bio ?? this.bio,
    );
  }

  Map<String, dynamic> toMap() => {
    'nome': nome,
    'username': username,
    'usernameLower': username.trim().toLowerCase(),
    'email': email,
    'bio': bio,
  };

  factory AppUser.fromMap(String id, Map<String, dynamic> map) {
    return AppUser(
      id: id,
      nome: (map['nome'] as String?) ?? '',
      username: (map['username'] as String?) ?? '',
      email: (map['email'] as String?) ?? '',
      bio: (map['bio'] as String?) ?? '',
    );
  }
}
