// register_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:muslim_calendar/common/widgets/ActionButtonWidget.dart';
import 'package:muslim_calendar/utils/validators/validation.dart';
import 'package:muslim_calendar/utils/constants/colors.dart';
import 'package:muslim_calendar/utils/constants/sizes.dart';

import '../../common/widgets/auth/shared_widgets.dart';
import '../../controllers/commonControllers/ActionButtonController.dart';


class RegisterScreen extends StatelessWidget {
  RegisterScreen({super.key});
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final ValidationUtils validationUtils = ValidationUtils();
  final buttonController1 = Get.put(ActionButtonController(), tag: 'registerBtn');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AuthHeader(),

                  const SizedBox(height: TSizes.spaceBtwInputFields * 1.5),

                  const Text(
                    'Create your account',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 8),

                  AuthFooterText(
                    text: 'Already have an account? ',
                    actionText: 'SIGN IN',
                    onActionPressed: () => Get.back(),
                  ),

                  const SizedBox(height: TSizes.spaceBtwInputFields * 1.5),

                  AuthFormField(
                    label: "Full Name",
                    controller: nameController,
                    validator: validationUtils.validateFullName,
                  ),

                  AuthFormField(
                    label: "Email",
                    controller: emailController,
                    validator: validationUtils.validateEmail,
                    keyboardType: TextInputType.emailAddress,
                  ),

                  AuthFormField(
                    label: "Password",
                    controller: passwordController,
                    validator: validationUtils.validatePassword,
                    isPassword: true,
                  ),

                  AuthFormField(
                    label: "Confirm Password",
                    controller: confirmPasswordController,
                    validator: (value) => validationUtils.validateConfirmPassword(
                        value,
                        passwordController.text
                    ),
                    isPassword: true,
                  ),

                  const SizedBox(height: TSizes.spaceBtwInputFields * 2),

                  ActionButtonWidget(
                    backgroundColor: TColors.primary,
                    textColor: TColors.white,
                    title: 'Register',
                    onPressed: _validateAndRegister,
                    controller: buttonController1,
                  ),

                  const SizedBox(height: 20),

                  AuthSocialButtons(
                    title: 'Sign Up',
                    onGooglePressed: _handleGoogleRegister,
                    onApplePressed: _handleAppleRegister,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _validateAndRegister() async {
    if (_formKey.currentState?.validate() ?? false) {
      // Only proceed if validation passes
      _handleRegister();
    }
  }

  Future<void> _handleRegister() async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    // Your login logic here
    debugPrint('Logging in with email: $email');
  }

  Future<void> _handleGoogleRegister() async {
    // Google login logic
  }

  Future<void> _handleAppleRegister() async {
    // Apple login logic
  }
}