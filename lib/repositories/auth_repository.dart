import 'dart:async';

import '../models/app_user.dart';

class AuthException implements Exception {
  final String message;
  AuthException(this.message);

  @override
  String toString() => message;
}

abstract class AuthRepository {
  Stream<AppUser?> authStateChanges();

  Future<AppUser> login(String email, String password);

  Future<AppUser> register({
    required String nome,
    required String username,
    required String email,
    required String password,
  });

  Future<void> logout();

  Future<AppUser> updateProfile(AppUser user);

  Future<void> sendPasswordResetEmail(String email);
}

class InMemoryAuthRepository implements AuthRepository {
  static final List<Map<String, String>> _credentials = [
    {'email': 'willy@teste.com', 'password': '123456', 'userId': 'u1'},
  ];

  static final List<AppUser> _users = [
    const AppUser(
      id: 'u1',
      nome: 'Usuario Teste',
      username: 'leitor_teste',
      email: 'willy@teste.com',
      bio: 'Apaixonado(a) por livros.',
    ),
  ];

  static int _counter = 1;

  final StreamController<AppUser?> _controller =
      StreamController<AppUser?>.broadcast();
  AppUser? _current;

  void _setCurrent(AppUser? user) {
    _current = user;
    _controller.add(user);
  }

  @override
  Stream<AppUser?> authStateChanges() async* {
    yield _current;
    yield* _controller.stream;
  }

  @override
  Future<AppUser> login(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final normalizedEmail = email.trim().toLowerCase();
    final cred = _credentials.where((c) => c['email'] == normalizedEmail);
    if (cred.isEmpty) {
      throw AuthException('Nao existe conta com este e-mail.');
    }
    if (cred.first['password'] != password) {
      throw AuthException('Senha incorreta.');
    }
    final user = _users.firstWhere((u) => u.id == cred.first['userId']);
    _setCurrent(user);
    return user;
  }

  @override
  Future<AppUser> register({
    required String nome,
    required String username,
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final normalizedEmail = email.trim().toLowerCase();
    final emailExists = _credentials.any((c) => c['email'] == normalizedEmail);
    if (emailExists) {
      throw AuthException('Ja existe uma conta com este e-mail.');
    }
    final usernameExists = _users.any(
      (u) => u.username.toLowerCase() == username.trim().toLowerCase(),
    );
    if (usernameExists) {
      throw AuthException('Este nome de usuario ja esta em uso.');
    }
    _counter++;
    final id = 'u$_counter';
    final user = AppUser(
      id: id,
      nome: nome.trim(),
      username: username.trim(),
      email: normalizedEmail,
    );
    _users.add(user);
    _credentials.add({
      'email': normalizedEmail,
      'password': password,
      'userId': id,
    });
    _setCurrent(user);
    return user;
  }

  @override
  Future<void> logout() async {
    _setCurrent(null);
  }

  @override
  Future<AppUser> updateProfile(AppUser user) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final usernameTaken = _users.any(
      (u) =>
          u.id != user.id &&
          u.username.toLowerCase() == user.username.trim().toLowerCase(),
    );
    if (usernameTaken) {
      throw AuthException('Este nome de usuario ja esta em uso.');
    }
    final index = _users.indexWhere((u) => u.id == user.id);
    if (index == -1) {
      throw AuthException('Usuario nao encontrado.');
    }
    _users[index] = user;
    if (_current?.id == user.id) _setCurrent(user);
    return user;
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    await Future.delayed(const Duration(milliseconds: 300));
  }
}
