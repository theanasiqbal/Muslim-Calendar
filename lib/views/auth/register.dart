// register_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:muslim_calendar/common/widgets/ActionButtonWidget.dart';
import 'package:muslim_calendar/utils/validators/validation.dart';
import 'package:muslim_calendar/utils/constants/colors.dart';
import 'package:muslim_calendar/utils/constants/sizes.dart';
import 'package:muslim_calendar/views/auth/otp.dart';

import '../../common/widgets/auth/shared_widgets.dart';
import '../../common/widgets/customSnackbar.dart';
import '../../controllers/commonControllers/ActionButtonController.dart';
import '../../controllers/features/auth/registerController.dart';
import '../../utils/loaders/circular_loader.dart';

class RegisterScreen extends StatelessWidget {
  RegisterScreen({super.key});
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final ValidationUtils validationUtils = ValidationUtils();

  final buttonController1 =
      Get.put(ActionButtonController(), tag: 'registerBtn');

  final registerController = Get.put(RegisterController());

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
                  AuthHeader(),
                  const SizedBox(height: TSizes.spaceBtwInputFields * 1.5),
                  Text(
                    "createYourAccount".tr,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  AuthFooterText(
                    text: "alreadyHaveAnAccount".tr,
                    actionText: "signInCap".tr,
                    onActionPressed: () => Get.back(),
                  ),
                  const SizedBox(height: TSizes.spaceBtwInputFields * 1.5),
                  AuthFormField(
                    label: "fullName".tr,
                    controller: nameController,
                    validator: validationUtils.validateFullName,
                  ),
                  AuthFormField(
                    label: "email".tr,
                    controller: emailController,
                    validator: validationUtils.validateEmail,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  AuthFormField(
                    label: "password".tr,
                    controller: passwordController,
                    validator: validationUtils.validatePassword,
                    isPassword: true,
                  ),
                  // AuthFormField(
                  //   label: "Confirm Password",
                  //   controller: confirmPasswordController,
                  //   validator: (value) =>
                  //       validationUtils.validateConfirmPassword(
                  //           value, passwordController.text),
                  //   isPassword: true,
                  // ),
                  const SizedBox(height: TSizes.spaceBtwInputFields * 2),
                  registerController.isLoading.value
                      ? const Center(
                          child: TCircularLoader(
                            foregroundColor: TColors.primary,
                            size: 34,
                          ),
                        )
                      : ActionButtonWidget(
                          backgroundColor: TColors.primary,
                          textColor: TColors.white,
                          title: "register".tr,
                          onPressed: () async {
                            if (_formKey.currentState!.validate()) {
                              await registerController.register(
                                email: emailController.text,
                                name: nameController.text,
                                password: passwordController.text,
                              );
                            }
                          },
                          controller: buttonController1,
                        ),
                  const SizedBox(height: 20),
                  //AuthSocialButtons(
                  //title: 'Sign Up',
                  //onGooglePressed: _handleGoogleRegister,
                  //onApplePressed: _handleAppleRegister,
                  //),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleGoogleRegister() async {
    // Google login logic
  }

  Future<void> _handleAppleRegister() async {
    // Apple login logic
  }
}
