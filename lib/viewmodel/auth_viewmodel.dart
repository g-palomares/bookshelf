import 'dart:async';

import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../repositories/auth_repository.dart';

enum AuthStatus { loading, authenticated, unauthenticated }

class AuthViewModel extends ChangeNotifier {
  AuthViewModel({
    required AuthRepository authRepository,
    VoidCallback? onSignedOut,
  }) : _authRepository = authRepository,
       _onSignedOut = onSignedOut {
    _sub = _authRepository.authStateChanges().listen(
      _onAuthChanged,
      onError: (_) => _onAuthChanged(null),
    );
  }

  final AuthRepository _authRepository;
  final VoidCallback? _onSignedOut;
  StreamSubscription<AppUser?>? _sub;

  AuthStatus status = AuthStatus.loading;
  AppUser? currentUser;
  bool isLoading = false;
  String? errorMessage;

  void _onAuthChanged(AppUser? user) {
    final wasAuthenticated = status == AuthStatus.authenticated;
    currentUser = user;
    status = user == null
        ? AuthStatus.unauthenticated
        : AuthStatus.authenticated;
    if (user == null && wasAuthenticated) _onSignedOut?.call();
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      await _authRepository.login(email, password);
      return true;
    } on AuthException catch (e) {
      errorMessage = e.message;
      return false;
    } catch (_) {
      errorMessage = 'Erro inesperado ao entrar. Tente novamente.';
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> register({
    required String nome,
    required String username,
    required String email,
    required String password,
  }) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      await _authRepository.register(
        nome: nome,
        username: username,
        email: email,
        password: password,
      );
      return true;
    } on AuthException catch (e) {
      errorMessage = e.message;
      return false;
    } catch (_) {
      errorMessage = 'Erro inesperado ao cadastrar. Tente novamente.';
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() => _authRepository.logout();

  bool isSavingProfile = false;
  String? profileError;

  Future<bool> updateProfile(AppUser update) async {
    isSavingProfile = true;
    profileError = null;
    notifyListeners();
    try {
      currentUser = await _authRepository.updateProfile(update);
      return true;
    } on AuthException catch (e) {
      profileError = e.message;
      return false;
    } catch (_) {
      profileError = 'Não foi possível salvar o perfil. Tente novamente.';
      return false;
    } finally {
      isSavingProfile = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
