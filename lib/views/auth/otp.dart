/*import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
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

class OtpScreen extends StatelessWidget {
  OtpScreen({super.key});

  final ValidationUtils validationUtils = Get.put(ValidationUtils());
  final verifyOtpController = Get.put(OtpController());
  final buttonController1 =
      Get.put(ActionButtonController(), tag: 'otpBtn'); // verify button

  @override
  Widget build(BuildContext context) {
    // Add null safety for arguments
    final args = Get.arguments as Map<String, dynamic>?;

    // Set default values if arguments are null
    verifyOtpController.isResetPass = args?['isResetPass'] ?? false;
    verifyOtpController.forgotEmail = args?['email'] ?? '';

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
          child: Obx(
            () {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AuthHeader(),
                  const SizedBox(height: TSizes.spaceBtwInputFields * 1.5),
                  Text(
                    verifyOtpController.isResetPass
                        ? "Verify it's your"
                        : 'Verify your account',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text.rich(
                    TextSpan(
                      text: "We've sent a verification code to your email ",
                      style:
                          const TextStyle(fontSize: 14, color: Colors.black87),
                      children: [
                        TextSpan(
                          text: verifyOtpController.isResetPass
                              ? verifyOtpController.forgotEmail
                              : verifyOtpController.email,
                          style: const TextStyle(color: TColors.primary),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: TSizes.spaceBtwInputFields * 1),

                  /// OTP Input
                  Pinput(
                    controller: verifyOtpController.otpController,
                    length: 4,
                    cursor: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 2,
                          height: 20,
                          color: TColors.primary,
                        ),
                      ],
                    ),
                    defaultPinTheme: PinTheme(
                      textStyle: const TextStyle(fontWeight: FontWeight.bold),
                      width: 55,
                      height: 55,
                      decoration: BoxDecoration(
                        border: Border.all(
                            color: TColors.lightMidDarkGrey, width: 1.4),
                        borderRadius:
                            const BorderRadius.all(Radius.circular(14)),
                        color: TColors.primary.withValues(alpha: .2),
                      ),
                    ),
                    submittedPinTheme: PinTheme(
                      textStyle: const TextStyle(fontWeight: FontWeight.bold),
                      width: 55,
                      height: 55,
                      decoration: BoxDecoration(
                        border: Border.all(color: TColors.primary, width: 1.4),
                        borderRadius:
                            const BorderRadius.all(Radius.circular(14)),
                        color: TColors.white,
                      ),
                    ),
                    focusedPinTheme: PinTheme(
                      textStyle: const TextStyle(fontWeight: FontWeight.bold),
                      width: 55,
                      height: 55,
                      decoration: BoxDecoration(
                        border: Border.all(color: TColors.primary, width: 1.4),
                        borderRadius:
                            const BorderRadius.all(Radius.circular(14)),
                        color: TColors.white,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                  const Text.rich(
                    TextSpan(
                      text: "Resend OTP ",
                      style: TextStyle(fontSize: 14, color: TColors.primary),
                      children: [
                        TextSpan(
                          text: "in 02:00",
                          style: TextStyle(color: TColors.mildGrey),
                        ),
                      ],
                    ),
                  ),

                  const Spacer(),

                  // Verify OTP Button
                  verifyOtpController.isLoading.value
                      ? const Center(
                          child: TCircularLoader(
                            foregroundColor: TColors.primary,
                            size: 34,
                          ),
                        )
                      : ActionButtonWidget(
                          backgroundColor: TColors.primary,
                          textColor: TColors.white,
                          title: 'Verify OTP',
                          onPressed: verifyOtpController.validateOtp,
                          controller: buttonController1,
                        ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
} */

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:muslim_calendar/utils/loaders/circular_loader.dart';
import 'package:pinput/pinput.dart';

import '../../common/widgets/ActionButtonWidget.dart';
import '../../common/widgets/auth/shared_widgets.dart';
import '../../controllers/commonControllers/ActionButtonController.dart';
import '../../controllers/features/auth/otpController.dart';
import '../../utils/constants/colors.dart';
import '../../utils/constants/sizes.dart';
import '../../utils/validators/validation.dart';

class OtpScreen extends StatelessWidget {
  OtpScreen({super.key});

  final ValidationUtils validationUtils = Get.put(ValidationUtils());
  final verifyOtpController = Get.put(OtpController());
  final buttonController1 =
      Get.put(ActionButtonController(), tag: 'otpBtn'); // verify button

  @override
  Widget build(BuildContext context) {
    // Add null safety for arguments
    final args = Get.arguments as Map<String, dynamic>?;

    // Set default values if arguments are null
    verifyOtpController.isResetPass = args?['isResetPass'] ?? false;
    verifyOtpController.forgotEmail = args?['email'] ?? '';

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
          child: Obx(
            () {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AuthHeader(
                    isOtpHeader: true,
                  ),
                  const SizedBox(height: TSizes.spaceBtwInputFields * 1.5),
                  Text(
                    verifyOtpController.isResetPass
                        ? "Verify it's your"
                        : 'Verify your account',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text.rich(
                    TextSpan(
                      text: "We've sent a verification code to your email ",
                      style:
                          const TextStyle(fontSize: 14, color: Colors.black87),
                      children: [
                        TextSpan(
                          text: verifyOtpController.isResetPass
                              ? verifyOtpController.forgotEmail
                              : verifyOtpController.email,
                          style: const TextStyle(color: TColors.primary),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: TSizes.spaceBtwInputFields * 1),

                  /// OTP Input
                  Pinput(
                    controller: verifyOtpController.otpController,
                    length: 4,
                    cursor: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 2,
                          height: 20,
                          color: TColors.primary,
                        ),
                      ],
                    ),
                    defaultPinTheme: PinTheme(
                      textStyle: const TextStyle(fontWeight: FontWeight.bold),
                      width: 55,
                      height: 55,
                      decoration: BoxDecoration(
                        border: Border.all(
                            color: TColors.lightMidDarkGrey, width: 1.4),
                        borderRadius:
                            const BorderRadius.all(Radius.circular(14)),
                        color: TColors.primary.withOpacity(.2),
                      ),
                    ),
                    submittedPinTheme: PinTheme(
                      textStyle: const TextStyle(fontWeight: FontWeight.bold),
                      width: 55,
                      height: 55,
                      decoration: BoxDecoration(
                        border: Border.all(color: TColors.primary, width: 1.4),
                        borderRadius:
                            const BorderRadius.all(Radius.circular(14)),
                        color: TColors.white,
                      ),
                    ),
                    focusedPinTheme: PinTheme(
                      textStyle: const TextStyle(fontWeight: FontWeight.bold),
                      width: 55,
                      height: 55,
                      decoration: BoxDecoration(
                        border: Border.all(color: TColors.primary, width: 1.4),
                        borderRadius:
                            const BorderRadius.all(Radius.circular(14)),
                        color: TColors.white,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Resend OTP section with conditional UI
                  Obx(() {
                    if (verifyOtpController.isResendLoading.value) {
                      return const Center(
                        child: TCircularLoader(
                          foregroundColor: TColors.primary,
                          size: 24,
                        ),
                      );
                    } else if (verifyOtpController.canResend.value) {
                      return TextButton(
                        onPressed: verifyOtpController.resendOtp,
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          alignment: Alignment.centerLeft,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          'Resend OTP',
                          style: TextStyle(
                            fontSize: 14,
                            color: TColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      );
                    } else {
                      return Text(
                        'Resend OTP in ${verifyOtpController.formattedTime}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: TColors.mildGrey,
                        ),
                      );
                    }
                  }),

                  const Spacer(),

                  // Verify OTP Button
                  verifyOtpController.isLoading.value
                      ? const Center(
                          child: TCircularLoader(
                            foregroundColor: TColors.primary,
                            size: 34,
                          ),
                        )
                      : ActionButtonWidget(
                          backgroundColor: TColors.primary,
                          textColor: TColors.white,
                          title: 'Verify OTP',
                          onPressed: verifyOtpController.validateOtp,
                          controller: buttonController1,
                        ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
