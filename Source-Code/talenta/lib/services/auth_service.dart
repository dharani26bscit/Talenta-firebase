import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_profile.dart';
import '../repositories/user_repository.dart';

class AuthService {
  AuthService({
    FirebaseAuth? auth,
    UserRepository? userRepository,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _userRepository = userRepository ?? UserRepository();

  final FirebaseAuth _auth;
  final UserRepository _userRepository;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    final UserCredential credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final User? user = credential.user;
    if (user != null) {
      final UserProfile? existing =
          await _userRepository.getUserProfile(user.uid);
      if (existing == null) {
        await _userRepository.saveUserProfile(
          UserProfile(
            uid: user.uid,
            name: user.displayName?.trim().isNotEmpty == true
                ? user.displayName!.trim()
                : (user.email ?? 'Talenta User'),
            email: user.email ?? email.trim(),
            createdAt: DateTime.now(),
          ),
        );
      }
    }
    return credential;
  }

  Future<UserCredential> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final String cleanName = name.trim();
    final String cleanEmail = email.trim();

    final UserCredential credential =
        await _auth.createUserWithEmailAndPassword(
      email: cleanEmail,
      password: password,
    );

    final User? user = credential.user;
    if (user != null) {
      await user.updateDisplayName(cleanName);
      await _userRepository.saveUserProfile(
        UserProfile(
          uid: user.uid,
          name: cleanName,
          email: cleanEmail,
          createdAt: DateTime.now(),
        ),
      );
    }

    return credential;
  }

  Future<void> sendPasswordResetEmail({required String email}) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}
