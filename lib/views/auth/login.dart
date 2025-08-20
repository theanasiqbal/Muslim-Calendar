import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:muslim_calendar/routes/app_routes.dart';
import 'package:muslim_calendar/views/auth/register.dart';
import '../../common/widgets/ActionButtonWidget.dart';
import '../../common/widgets/auth/shared_widgets.dart';
import '../../controllers/commonControllers/ActionButtonController.dart';
import '../../utils/constants/colors.dart';
import '../../utils/constants/sizes.dart';
import '../../utils/validators/validation.dart';

class LoginScreen extends StatelessWidget {
  LoginScreen({super.key});
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final ValidationUtils validationUtils = ValidationUtils();
  final buttonController1 = Get.put(ActionButtonController(), tag: 'loginBtn');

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
                    'Your spiritual planner awaits, Sign In to continue.',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  AuthFooterText(
                    text: 'New on Muslim Calendar app? ',
                    actionText: 'SIGN UP',
                    onActionPressed: () =>
                        Get.toNamed(AppRoutes.registerScreen),
                  ),
                  const SizedBox(height: TSizes.spaceBtwInputFields * 1.5),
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
                  const SizedBox(height: TSizes.spaceBtwInputFields * 2),
                  ActionButtonWidget(
                    backgroundColor: TColors.primary,
                    textColor: TColors.white,
                    title: 'Sign In',
                    onPressed: _validateAndLogin,
                    controller: buttonController1,
                  ),
                  const SizedBox(height: 20),
                  AuthSocialButtons(
                    title: 'Sign In',
                    onGooglePressed: _handleGoogleLogin,
                    onApplePressed: _handleAppleLogin,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _validateAndLogin() async {
    if (_formKey.currentState?.validate() ?? false) {
      // Only proceed if validation passes
      _handleLogin();
    }
  }

  Future<void> _handleLogin() async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    // Your login logic here
    debugPrint('Logging in with email: $email');
  }

  Future<void> _handleGoogleLogin() async {
    // Google login logic
  }

  Future<void> _handleAppleLogin() async {
    // Apple login logic
  }
}
