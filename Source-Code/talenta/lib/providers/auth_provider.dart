import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import '../models/user_profile.dart';
import '../repositories/user_repository.dart';
import '../services/auth_service.dart';

class AppAuthProvider extends ChangeNotifier {
  AppAuthProvider([
    this._authService,
    this._userRepository,
  ]) {
    _init();
  }

  AuthService? _authService;
  UserRepository? _userRepository;
  StreamSubscription<User?>? _authSub;
  StreamSubscription<UserProfile?>? _profileSub;

  User? _user;
  UserProfile? _profile;
  bool _isInitialized = false;
  bool _isBusy = false;

  User? get user => _user;
  UserProfile? get profile => _profile;
  bool get isInitialized => _isInitialized;
  bool get isBusy => _isBusy;
  bool get isAuthenticated => _user != null;

  AuthService get _resolvedAuthService => _authService ??= AuthService();
  UserRepository get _resolvedUserRepository =>
      _userRepository ??= UserRepository();

  void _init() {
    if (Firebase.apps.isEmpty) {
      _isInitialized = true;
      return;
    }

    _user = _resolvedAuthService.currentUser;
    _isInitialized = true;
    _listenToProfile(_user?.uid);

    _authSub = _resolvedAuthService.authStateChanges.listen((User? nextUser) {
      _user = nextUser;
      _listenToProfile(nextUser?.uid);
      notifyListeners();
    });
  }

  void _listenToProfile(String? uid) {
    _profileSub?.cancel();
    _profileSub = null;
    if (uid == null) {
      _profile = null;
      return;
    }
    _profileSub = _resolvedUserRepository.watchUserProfile(uid).listen(
      (UserProfile? profile) {
        _profile = profile;
        notifyListeners();
      },
    );
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    _setBusy(true);
    try {
      await _resolvedAuthService.signIn(email: email, password: password);
    } finally {
      _setBusy(false);
    }
  }

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    _setBusy(true);
    try {
      await _resolvedAuthService.signUp(
        name: name,
        email: email,
        password: password,
      );
    } finally {
      _setBusy(false);
    }
  }

  Future<void> signInWithDemoAccount() async {
    _setBusy(true);
    try {
      await _resolvedAuthService.signInWithDemoAccount();
    } finally {
      _setBusy(false);
    }
  }

  Future<void> sendPasswordResetEmail({required String email}) async {
    _setBusy(true);
    try {
      await _resolvedAuthService.sendPasswordResetEmail(email: email);
    } finally {
      _setBusy(false);
    }
  }

  Future<void> signOut() async {
    _setBusy(true);
    try {
      if (Firebase.apps.isNotEmpty) {
        await _resolvedAuthService.signOut();
      }
      _user = null;
      _profile = null;
      notifyListeners();
    } finally {
      _setBusy(false);
    }
  }

  void _setBusy(bool value) {
    _isBusy = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _profileSub?.cancel();
    super.dispose();
  }
}

class AuthScope extends InheritedNotifier<AppAuthProvider> {
  const AuthScope({
    super.key,
    required AppAuthProvider authProvider,
    required super.child,
  }) : super(notifier: authProvider);

  static AppAuthProvider? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<AuthScope>()?.notifier;
  }

  static AppAuthProvider of(BuildContext context) {
    final AppAuthProvider? provider = maybeOf(context);
    assert(provider != null, 'No AuthScope found in widget tree');
    return provider!;
  }
}
