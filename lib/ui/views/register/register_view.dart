import 'package:flutter/material.dart';
import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:stacked/stacked.dart';
import 'package:template_project/ui/common/components/custom_button.dart';
import 'package:template_project/ui/common/components/custom_input_field.dart';
import 'package:template_project/ui/common/components/logo_component.dart';
import 'package:template_project/ui/views/register/register_viewmodel.dart';

class RegisterView extends StackedView<RegisterViewModel> {
  const RegisterView({super.key});

  @override
  Widget builder(BuildContext context, RegisterViewModel viewModel, Widget? child) {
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
                  'Create Account',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Fill in your details to get started',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.hintColor,
                  ),
                ),
                const SizedBox(height: 32),
                CustomInputField(
                  controller: viewModel.nameController,
                  hintText: 'Full Name',
                  inputType: InputType.text,
                  prefixIcon: Icon(Icons.person_outline, color: theme.hintColor, size: 20),
                ),
                const SizedBox(height: 16),
                CustomInputField(
                  controller: viewModel.emailController,
                  hintText: 'Email',
                  inputType: InputType.email,
                  prefixIcon: Icon(Icons.email_outlined, color: theme.hintColor, size: 20),
                ),
                const SizedBox(height: 16),
                CustomInputField(
                  controller: viewModel.phoneController,
                  hintText: 'Phone Number',
                  inputType: InputType.phone,
                  prefixIcon: Icon(Icons.phone_outlined, color: theme.hintColor, size: 20),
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
                const SizedBox(height: 16),
                CustomInputField(
                  controller: viewModel.confirmPasswordController,
                  hintText: 'Confirm Password',
                  inputType: InputType.password,
                  obscureText: viewModel.obscureConfirmPassword,
                  onToggleVisibility: viewModel.toggleConfirmPasswordVisibility,
                  prefixIcon: Icon(Icons.lock_outline, color: theme.hintColor, size: 20),
                ),
                const SizedBox(height: 24),
                CustomButton(
                  text: 'Register',
                  isLoading: viewModel.isBusy,
                  onPressed: viewModel.register,
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Already have an account? ',
                      style: TextStyle(color: theme.hintColor),
                    ),
                    GestureDetector(
                      onTap: viewModel.navigateToLogin,
                      child: Text(
                        'Login',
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
  RegisterViewModel viewModelBuilder(BuildContext context) => RegisterViewModel();
}
