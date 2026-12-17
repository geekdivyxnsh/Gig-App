import 'package:firebase_auth/firebase_auth.dart';

import 'package:gig_task_manager/core/error/exceptions.dart';
import 'package:gig_task_manager/features/auth/data/datasources/auth_error_messages.dart';
import 'package:gig_task_manager/features/auth/data/models/app_user_mapper.dart';
import 'package:gig_task_manager/features/auth/domain/entities/app_user.dart';

abstract interface class AuthRemoteDataSource {
  Stream<AppUser?> authStateChanges();

  Future<AppUser> signIn({required String email, required String password});

  Future<AppUser> signUp({
    required String name,
    required String email,
    required String password,
  });

  Future<void> signOut();

  Future<void> sendPasswordReset(String email);
}

/// Firebase Authentication (email/password) implementation.
/// Throws [AuthException] with a user-friendly message on failure.
class FirebaseAuthDataSource implements AuthRemoteDataSource {
  FirebaseAuthDataSource(this._auth);

  final FirebaseAuth _auth;

  // `userChanges` (unlike `authStateChanges`) also fires after the display
  // name is set during sign up, so the greeting updates immediately.
  @override
  Stream<AppUser?> authStateChanges() =>
      _auth.userChanges().map((user) => user?.toAppUser());

  @override
  Future<AppUser> signIn({required String email, required String password}) =>
      _run(() async {
        final credential = await _auth.signInWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
        return credential.user!.toAppUser();
      });

  @override
  Future<AppUser> signUp({
    required String name,
    required String email,
    required String password,
  }) =>
      _run(() async {
        final credential = await _auth.createUserWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
        final user = credential.user!;
        if (name.trim().isNotEmpty) {
          await user.updateDisplayName(name.trim());
          await user.reload();
        }
        return (_auth.currentUser ?? user).toAppUser();
      });

  @override
  Future<void> signOut() => _run(_auth.signOut);

  @override
  Future<void> sendPasswordReset(String email) =>
      _run(() => _auth.sendPasswordResetEmail(email: email.trim()));

  Future<T> _run<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FirebaseAuthException catch (e) {
      throw AuthException(AuthErrorMessages.fromCode(e.code));
    }
  }
}
