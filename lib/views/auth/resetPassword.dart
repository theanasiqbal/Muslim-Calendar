// register_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:muslim_calendar/common/widgets/ActionButtonWidget.dart';
import 'package:muslim_calendar/controllers/features/auth/resetController.dart';
import 'package:muslim_calendar/utils/validators/validation.dart';
import 'package:muslim_calendar/utils/constants/colors.dart';
import 'package:muslim_calendar/utils/constants/sizes.dart';
import 'package:muslim_calendar/views/auth/otp.dart';

import '../../common/widgets/auth/shared_widgets.dart';
import '../../common/widgets/customSnackbar.dart';
import '../../controllers/commonControllers/ActionButtonController.dart';
import '../../controllers/features/auth/registerController.dart';
import '../../utils/loaders/circular_loader.dart';

class ResetPassword extends StatelessWidget {
  ResetPassword({super.key});

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  final ValidationUtils validationUtils = ValidationUtils();

  final buttonController1 =
      Get.put(ActionButtonController(), tag: 'registerBtn');
  final resetPasswordController = Get.put(ResetPasswordController());

  @override
  Widget build(BuildContext context) {
    print('ResetPassword screen created');
    print('Arguments received: ${Get.arguments}');
    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AuthHeader(),
                const SizedBox(height: TSizes.spaceBtwInputFields * 1.5),
                const Text(
                  'Set New Password',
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
                  label: "Password",
                  controller: passwordController,
                  validator: validationUtils.validatePassword,
                  isPassword: true,
                ),
                AuthFormField(
                  label: "Confirm Password",
                  controller: confirmPasswordController,
                  validator: (value) => validationUtils.validateConfirmPassword(
                      value, passwordController.text),
                  isPassword: true,
                ),
                const SizedBox(height: TSizes.spaceBtwInputFields * 2),

                /// 👇 Push button to bottom
                const Spacer(),

                Obx(
                  () => resetPasswordController.isLoading.value
                      ? const Center(
                          child: TCircularLoader(
                            foregroundColor: TColors.primary,
                            size: 34,
                          ),
                        )
                      : ActionButtonWidget(
                          backgroundColor: TColors.primary,
                          textColor: TColors.white,
                          title: 'Reset password',
                          onPressed: () async {
                            if (_formKey.currentState!.validate()) {
                              // ✅ Fix: Add null safety for arguments
                              final arguments =
                                  Get.arguments as Map<String, dynamic>?;

                              if (arguments == null) {
                                CustomSnackBar.showError(
                                    message:
                                        "Invalid session. Please try again.");
                                Get.back();
                                return;
                              }

                              final otp = arguments['otp'] as String?;
                              final email = arguments['email'] as String?;

                              if (otp == null || email == null) {
                                CustomSnackBar.showError(
                                    message:
                                        "Missing required information. Please try again.");
                                Get.back();
                                return;
                              }

                              await resetPasswordController.resetPassword(
                                password: passwordController.text,
                                otp: otp,
                                email: email,
                              );
                            }
                          },
                          controller: buttonController1,
                        ),
                ),
              ],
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
