import '../entities/authenticated_user.dart';

abstract interface class AuthRepository {
  Stream<AuthenticatedUser?> authStateChanges();
  Future<AuthenticatedUser> signInWithGoogle();
  Future<void> signOut();
}
