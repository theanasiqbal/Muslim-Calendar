import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:muslim_calendar/controllers/features/auth/forgotPasswordController.dart';
import 'package:muslim_calendar/utils/loaders/circular_loader.dart';
import 'package:pinput/pinput.dart';

import '../../common/widgets/ActionButtonWidget.dart';
import '../../common/widgets/auth/shared_widgets.dart';
import '../../controllers/commonControllers/ActionButtonController.dart';
import '../../controllers/features/auth/otpController.dart';
import '../../utils/constants/colors.dart';
import '../../utils/constants/sizes.dart';
import '../../utils/helpers/user_preference.dart';
import '../../utils/validators/validation.dart';

class ForgotPassword extends StatelessWidget {
  ForgotPassword({super.key});
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final ValidationUtils validationUtils = Get.put(ValidationUtils());
  final TextEditingController emailController = TextEditingController();

  final forgotController = Get.put(ForgotPasswordController());
  final buttonController1 =
      Get.put(ActionButtonController(), tag: 'otpBtn'); // verify button

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
          child: Obx(
            () {
              return Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AuthHeader(),
                    const SizedBox(height: TSizes.spaceBtwInputFields * 1.5),
                    const Text(
                      "Forgot Password?",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 10),
                    AuthFooterText(
                      text: 'Already have an account? ',
                      actionText: 'SIGN IN',
                      onActionPressed: () => Get.back(),
                    ),

                    // Text.rich(
                    //   TextSpan(
                    //     text: "",
                    //     style:
                    //     const TextStyle(fontSize: 14, color: Colors.black87),
                    //     children: [
                    //       TextSpan(
                    //         text: verifyOtpController.email,
                    //         style: const TextStyle(color: TColors.primary),
                    //       ),
                    //     ],
                    //   ),
                    // ),
                    const SizedBox(height: TSizes.spaceBtwInputFields * 1),
                    AuthFormField(
                      label: "Email",
                      controller: emailController,
                      validator: validationUtils.validateEmail,
                      keyboardType: TextInputType.emailAddress,
                    ),

                    const Spacer(),

                    forgotController.isLoading.value
                        ? const Center(
                            child: TCircularLoader(
                              foregroundColor: TColors.primary,
                              size: 34,
                            ),
                          )
                        : ActionButtonWidget(
                            backgroundColor: TColors.primary,
                            textColor: TColors.white,
                            title: 'Send Otp',
                            onPressed: () async {
                              if (_formKey.currentState!.validate()) {
                                await forgotController.forgotPassword(
                                  email: emailController.text,
                                );
                              }
                            },
                            controller: buttonController1,
                          ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// OTP Validation Function
}
