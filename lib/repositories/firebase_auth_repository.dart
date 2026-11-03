import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user.dart';
import 'auth_repository.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  Completer<AppUser?>? _registration;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _db.collection('users').doc(uid);

  DocumentReference<Map<String, dynamic>> _usernameDoc(String lower) =>
      _db.collection('usernames').doc(lower);

  Future<AppUser?> _fetchUser(String uid) async {
    final snap = await _userDoc(uid).get();
    final data = snap.data();
    if (!snap.exists || data == null) return null;
    return AppUser.fromMap(uid, data);
  }

  @override
  Stream<AppUser?> authStateChanges() {
    return _auth.authStateChanges().asyncMap((fbUser) async {
      if (fbUser == null) return null;
      final registration = _registration;
      if (registration != null) return registration.future;
      return _fetchUser(fbUser.uid);
    });
  }

  @override
  Future<AppUser> login(String email, String password) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = await _fetchUser(cred.user!.uid);
      if (user == null) {
        await _auth.signOut();
        throw AuthException('Perfil do usuario nao encontrado.');
      }
      return user;
    } on FirebaseAuthException catch (e) {
      throw AuthException(e.message ?? e.code);
    }
  }

  @override
  Future<AppUser> register({
    required String nome,
    required String username,
    required String email,
    required String password,
  }) async {
    final registration = Completer<AppUser?>();
    _registration = registration;

    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim().toLowerCase(),
        password: password,
      );
      final fbUser = cred.user!;
      final uid = fbUser.uid;

      final user = AppUser(
        id: uid,
        nome: nome.trim(),
        username: username.trim(),
        email: email.trim().toLowerCase(),
      );
      final lower = user.username.toLowerCase();

      try {
        await _db.runTransaction((tx) async {
          final taken = await tx.get(_usernameDoc(lower));
          if (taken.exists) {
            throw AuthException('Este nome de usuario ja esta em uso.');
          }
          tx.set(_usernameDoc(lower), {'uid': uid});
          tx.set(_userDoc(uid), {
            ...user.toMap(),
            'createdAt': FieldValue.serverTimestamp(),
          });
        });
      } catch (_) {
        await fbUser.delete();
        rethrow;
      }

      registration.complete(user);
      return user;
    } on FirebaseAuthException catch (e) {
      throw AuthException(e.message ?? e.code);
    } finally {
      if (!registration.isCompleted) registration.complete(null);
      _registration = null;
    }
  }

  @override
  Future<void> logout() => _auth.signOut();

  @override
  Future<AppUser> updateProfile(AppUser user) async {
    final uid = user.id;
    if (_auth.currentUser?.uid != uid) {
      throw AuthException('Sessao invalida. Entre novamente.');
    }

    final updated = user.copyWith(
      nome: user.nome.trim(),
      username: user.username.trim(),
      bio: user.bio.trim(),
    );
    final newLower = updated.username.toLowerCase();

    try {
      await _db.runTransaction((tx) async {
        final userSnap = await tx.get(_userDoc(uid));
        if (!userSnap.exists) {
          throw AuthException('Usuario nao encontrado.');
        }
        final oldLower = (userSnap.data()!['usernameLower'] as String?) ?? '';

        if (oldLower != newLower) {
          final taken = await tx.get(_usernameDoc(newLower));
          if (taken.exists) {
            throw AuthException('Este nome de usuario ja esta em uso.');
          }
          tx.set(_usernameDoc(newLower), {'uid': uid});
          if (oldLower.isNotEmpty) tx.delete(_usernameDoc(oldLower));
        }

        tx.update(_userDoc(uid), {
          'nome': updated.nome,
          'username': updated.username,
          'usernameLower': newLower,
          'bio': updated.bio,
        });
      });
      return updated;
    } on FirebaseException catch (e) {
      throw AuthException(e.message ?? e.code);
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw AuthException(e.message ?? e.code);
    }
  }
}
