import 'package:flutter/material.dart';
import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:stacked/stacked.dart';
import 'package:template_project/ui/common/components/custom_button.dart';
import 'package:template_project/ui/common/components/custom_input_field.dart';
import 'package:template_project/ui/common/components/logo_component.dart';
import 'package:template_project/ui/views/login/login_viewmodel.dart';

class LoginView extends StackedView<LoginViewModel> {
  const LoginView({super.key});

  @override
  Widget builder(BuildContext context, LoginViewModel viewModel, Widget? child) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(child: LogoComponent(width: 100, height: 80)),
                const SizedBox(height: 12),
                Text(
                  'Welcome Back',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Sign in to continue',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.hintColor,
                  ),
                ),
                const SizedBox(height: 32),
                CustomInputField(
                  controller: viewModel.emailController,
                  hintText: 'Email',
                  inputType: InputType.email,
                  prefixIcon: Icon(Icons.email_outlined, color: theme.hintColor, size: 20),
                ),
                const SizedBox(height: 16),
                CustomInputField(
                  controller: viewModel.passwordController,
                  hintText: 'Password',
                  inputType: InputType.password,
                  obscureText: viewModel.obscurePassword,
                  onToggleVisibility: viewModel.togglePasswordVisibility,
                  prefixIcon: Icon(Icons.lock_outline, color: theme.hintColor, size: 20),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: viewModel.navigateToForgotPassword,
                    child: Text(
                      'Forgot Password?',
                      style: TextStyle(
                        color: theme.primaryColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                CustomButton(
                  text: 'Login',
                  isLoading: viewModel.isBusy,
                  onPressed: viewModel.login,
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(child: Divider(color: theme.hintColor.withOpacity(0.3))),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text('OR', style: TextStyle(color: theme.hintColor)),
                    ),
                    Expanded(child: Divider(color: theme.hintColor.withOpacity(0.3))),
                  ],
                ),
                const SizedBox(height: 24),
                CustomButton(
                  text: 'Sign in with Google',
                  onPressed: viewModel.signInWithGoogle,
                  backgroundColor: Colors.white,
                  textColor: Colors.black87,
                  prefixIcon: const Icon(Icons.g_mobiledata_rounded, color: Colors.red, size: 24),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Don't have an account? ",
                      style: TextStyle(color: theme.hintColor),
                    ),
                    GestureDetector(
                      onTap: viewModel.navigateToRegister,
                      child: Text(
                        'Register',
                        style: TextStyle(
                          color: theme.primaryColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  LoginViewModel viewModelBuilder(BuildContext context) => LoginViewModel();
}
