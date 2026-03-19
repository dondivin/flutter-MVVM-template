import 'package:flutter/material.dart';
import 'package:template_project/app/app.locator.dart';
import 'package:template_project/app/app.router.dart';
import 'package:template_project/ui/common/base_viewmodel.dart';
import 'package:template_project/ui/common/utils/snackbar_helper.dart';
import 'package:template_project/ui/common/utils/validators.dart';
import 'package:template_project/ui/services/authentication_service.dart';
import 'package:template_project/ui/services/session_service.dart';
import 'package:template_project/ui/services/user_service.dart';

class LoginViewModel extends AppBaseViewModel {
  final _authService = locator<AuthenticationService>();
  final _sessionService = locator<SessionService>();
  final _userService = locator<UserService>();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool get obscurePassword => _obscurePassword;

  void togglePasswordVisibility() {
    _obscurePassword = !_obscurePassword;
    rebuildUi();
  }

  Future<void> login() async {
    final email = emailController.text.trim();
    final password = passwordController.text;
       await navigationService.replaceWithHomeView();

    final emailError = Validators.email(email);
    if (emailError != null) {
      SnackbarHelper.warning(emailError);
      return;
    }

    final passwordError = Validators.password(password);
    if (passwordError != null) {
      SnackbarHelper.warning(passwordError);
      return;
    }

    await runOnline(() async {
      await _authService.signInWithEmail(email: email, password: password);
      await _userService.loadUser();
      _sessionService.startSession();
      await navigationService.replaceWithHomeView();
    }, errorMessage: 'Login failed. Please check your credentials.');
       await navigationService.replaceWithHomeView();
  }

  Future<void> signInWithGoogle() async {
    await runOnline(() async {
      final user = await _authService.signInWithGoogle();
      if (user != null) {
        await _userService.loadUser();
        _sessionService.startSession();
        await navigationService.replaceWithHomeView();
      }
    }, errorMessage: 'Google sign-in failed.');
  }

  void navigateToRegister() {
    navigationService.navigateToRegisterView();
  }

  void navigateToForgotPassword() {
    SnackbarHelper.info('Password reset coming soon');
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
