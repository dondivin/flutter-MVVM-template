import 'package:flutter/material.dart';
import 'package:template_project/app/app.locator.dart';
import 'package:template_project/app/app.router.dart';
import 'package:template_project/ui/common/base_viewmodel.dart';
import 'package:template_project/ui/common/utils/snackbar_helper.dart';
import 'package:template_project/ui/common/utils/validators.dart';
import 'package:template_project/ui/services/authentication_service.dart';
import 'package:template_project/ui/services/session_service.dart';
import 'package:template_project/ui/services/user_service.dart';

class RegisterViewModel extends AppBaseViewModel {
  final _authService = locator<AuthenticationService>();
  final _sessionService = locator<SessionService>();
  final _userService = locator<UserService>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool get obscurePassword => _obscurePassword;

  bool _obscureConfirmPassword = true;
  bool get obscureConfirmPassword => _obscureConfirmPassword;

  void togglePasswordVisibility() {
    _obscurePassword = !_obscurePassword;
    rebuildUi();
  }

  void toggleConfirmPasswordVisibility() {
    _obscureConfirmPassword = !_obscureConfirmPassword;
    rebuildUi();
  }

  Future<void> register() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final phone = phoneController.text.trim();
    final password = passwordController.text;
    final confirmPassword = confirmPasswordController.text;

    final nameError = Validators.required(name, 'Name');
    if (nameError != null) {
      SnackbarHelper.warning(nameError);
      return;
    }

    final emailError = Validators.email(email);
    if (emailError != null) {
      SnackbarHelper.warning(emailError);
      return;
    }

    if (phone.isNotEmpty) {
      final phoneError = Validators.phone(phone);
      if (phoneError != null) {
        SnackbarHelper.warning(phoneError);
        return;
      }
    }

    final passwordError = Validators.strongPassword(password);
    if (passwordError != null) {
      SnackbarHelper.warning(passwordError);
      return;
    }

    final confirmError = Validators.confirmPassword(confirmPassword, password);
    if (confirmError != null) {
      SnackbarHelper.warning(confirmError);
      return;
    }

    await runOnline(() async {
      await _authService.registerWithEmail(
        email: email,
        password: password,
        name: name,
        phone: phone.isNotEmpty ? phone : null,
      );
      await _userService.loadUser();
      _sessionService.startSession();
      SnackbarHelper.success('Account created successfully');
      await navigationService.replaceWithHomeView();
    }, errorMessage: 'Registration failed. Please try again.');
  }

  void navigateToLogin() {
    navigationService.replaceWithLoginView();
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }
}
