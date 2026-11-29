import 'package:firebase_auth/firebase_auth.dart' as fb;

import '../models/app_user.dart';
import 'auth_service.dart';

class FirebaseAuthService implements AuthService {
  final fb.FirebaseAuth _auth = fb.FirebaseAuth.instance;

  AppUser _toAppUser(fb.User user) {
    return AppUser(
      uid: user.uid,
      name: user.displayName ?? '',
      email: user.email ?? '',
    );
  }

  @override
  Future<AppUser?> restoreSession() async {
    final user = await _auth.authStateChanges().first;
    return user == null ? null : _toAppUser(user);
  }

  @override
  Future<AppUser> signUp(
    String name,
    String email,
    String password,
  ) async {
    try {
      final result = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      await result.user!.updateDisplayName(name.trim());
      await result.user!.reload();

      return _toAppUser(_auth.currentUser!);
    } on fb.FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        throw const AuthException('auth_email_exists');
      }

      throw const AuthException('auth_generic');
    }
  }

  @override
  Future<AppUser> signIn(
    String email,
    String password,
  ) async {
    try {
      final result = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      return _toAppUser(result.user!);
    } on fb.FirebaseAuthException catch (e) {
      if ([
        'invalid-credential',
        'user-not-found',
        'wrong-password',
      ].contains(e.code)) {
        throw const AuthException('auth_wrong_credentials');
      }

      throw const AuthException('auth_generic');
    }
  }

  @override
  Future<void> signOut() async {
    await _auth.signOut();
  }

  @override
  Future<void> changePassword(
    String uid,
    String currentPassword,
    String newPassword,
  ) async {
    final user = _auth.currentUser;

    if (user == null || user.uid != uid) {
      throw const AuthException('auth_generic');
    }

    try {
      final credential = fb.EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );

      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(newPassword);
    } on fb.FirebaseAuthException catch (e) {
      if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        throw const AuthException('auth_wrong_credentials');
      }

      throw const AuthException('auth_generic');
    }
  }

  @override
  Future<AppUser> updateProfile(
    String uid,
    String name,
    String email,
  ) async {
    final user = _auth.currentUser;

    if (user == null || user.uid != uid) {
      throw const AuthException('auth_generic');
    }

    try {
      final newEmail = email.trim();

      if (newEmail != user.email) {
        await user.verifyBeforeUpdateEmail(newEmail);
      }

      await user.updateDisplayName(name.trim());
      await user.reload();

      return _toAppUser(_auth.currentUser!);
    } on fb.FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        throw const AuthException('auth_email_exists');
      }

      throw const AuthException('auth_generic');
    }
  }
}
