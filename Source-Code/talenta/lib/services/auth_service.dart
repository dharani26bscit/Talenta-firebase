import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_profile.dart';
import '../repositories/user_repository.dart';

class AuthService {
  AuthService({
    FirebaseAuth? auth,
    UserRepository? userRepository,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _userRepository = userRepository ?? UserRepository();

  static const String demoEmail = 'demo@talenta.app';
  static const String demoPassword = 'TalentaDemo@2026';
  static const String demoName = 'Talenta Demo';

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

  Future<UserCredential> signInWithDemoAccount() async {
    try {
      return await signIn(email: demoEmail, password: demoPassword);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found' || e.code == 'invalid-credential') {
        final UserCredential credential = await signUp(
          name: demoName,
          email: demoEmail,
          password: demoPassword,
        );
        final User? user = credential.user;
        if (user != null) {
          await _userRepository.saveUserProfile(
            UserProfile(
              uid: user.uid,
              name: demoName,
              email: demoEmail,
              bio: 'Exploring Talenta with the official demo account.',
              skillsOffered: const ['Flutter Architecture', 'UI/UX Design'],
              skillsLearning: const ['Spanish', 'Music Theory'],
              createdAt: DateTime.now(),
            ),
          );
        }
        return credential;
      }
      rethrow;
    }
  }

  Future<void> sendPasswordResetEmail({required String email}) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}
