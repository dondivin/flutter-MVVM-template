import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:stacked/stacked.dart';
import 'package:template_project/app/app.locator.dart';
import 'package:template_project/ui/common/model/user_model.dart';
import 'package:template_project/ui/common/repo/user_repo.dart';
import 'package:template_project/ui/services/logger_service.dart';
import 'package:template_project/ui/services/shared_preferences_service.dart';

class AuthenticationService with ListenableServiceMixin {
  final _googleSignIn = GoogleSignIn();
  final _firebaseAuth = FirebaseAuth.instance;
  final _userRepo = locator<UserRepository>();
  final _sharedPrefs = locator<SharedPreferencesService>();

  final ReactiveValue<bool> _isLoggedIn = ReactiveValue<bool>(false);
  bool get isLoggedIn => _isLoggedIn.value;

  User? _firebaseUser;
  User? get firebaseUser => _firebaseUser;

  AppUser? _appUser;
  AppUser? get appUser => _appUser;

  AuthenticationService() {
    listenToReactiveValues([_isLoggedIn]);
    _firebaseAuth.authStateChanges().listen(_onAuthStateChanged);
  }

  void _onAuthStateChanged(User? user) async {
    _firebaseUser = user;
    _isLoggedIn.value = user != null;

    if (user != null) {
      _appUser = await _userRepo.getUser(user.uid);
      await _sharedPrefs.saveSession(
        userId: user.uid,
        email: user.email ?? '',
        name: _appUser?.name ?? user.displayName ?? '',
        role: _appUser?.role.name,
      );
      LoggerService.info('User authenticated: ${user.uid}', tag: 'Auth');
    } else {
      _appUser = null;
    }
    notifyListeners();
  }

  Future<User?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return credential.user;
    } on FirebaseAuthException catch (e) {
      LoggerService.error('Email sign-in failed', tag: 'Auth', error: e);
      throw _mapAuthError(e);
    }
  }

  Future<User?> registerWithEmail({
    required String email,
    required String password,
    required String name,
    String? phone,
  }) async {
    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      if (credential.user != null) {
        final user = AppUser(
          id: credential.user!.uid,
          email: email.trim(),
          name: name.trim(),
          phoneNumber: phone?.trim(),
        );
        await _userRepo.saveUser(user.toFirestore());
      }

      return credential.user;
    } on FirebaseAuthException catch (e) {
      LoggerService.error('Registration failed', tag: 'Auth', error: e);
      throw _mapAuthError(e);
    }
  }

  Future<User?> signInWithGoogle() async {
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null;

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential =
          await _firebaseAuth.signInWithCredential(credential);
      return userCredential.user;
    } catch (e) {
      LoggerService.error('Google sign-in failed', tag: 'Auth', error: e);
      return null;
    }
  }

  Future<String?> sendPasswordResetEmail(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email.trim());
      return null;
    } on FirebaseAuthException catch (e) {
      return _mapAuthError(e);
    }
  }

  Future<String?> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) return 'No authenticated user';

      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(newPassword);
      return null;
    } on FirebaseAuthException catch (e) {
      return _mapAuthError(e);
    }
  }

  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
    } catch (_) {}
    try {
      await _firebaseAuth.signOut();
    } catch (_) {}
    _isLoggedIn.value = false;
    _firebaseUser = null;
    _appUser = null;
    notifyListeners();
  }

  String _mapAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'An account with this email already exists.';
      case 'invalid-email':
        return 'The email address is not valid.';
      case 'weak-password':
        return 'The password is too weak.';
      case 'user-not-found':
        return 'No user found with this email.';
      case 'wrong-password':
        return 'Incorrect password.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'requires-recent-login':
        return 'Please sign in again to perform this action.';
      default:
        return e.message ?? 'Authentication failed. Please try again.';
    }
  }
}
