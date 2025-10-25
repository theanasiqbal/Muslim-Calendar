import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:muslim_calendar/routes/app_routes.dart';
import '../../common/widgets/ActionButtonWidget.dart';
import '../../common/widgets/auth/shared_widgets.dart';
import '../../controllers/commonControllers/ActionButtonController.dart';
import '../../controllers/features/auth/loginController.dart';
import '../../utils/constants/colors.dart';
import '../../utils/constants/sizes.dart';
import '../../utils/loaders/circular_loader.dart';
import '../../utils/validators/validation.dart';

class LoginScreen extends StatelessWidget {
  LoginScreen({super.key});
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final ValidationUtils validationUtils = ValidationUtils();
  final buttonController1 = Get.put(ActionButtonController(), tag: 'loginBtn');
  final loginController = Get.put(LoginController());
  final RxBool _submitted = false.obs;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Obx(() => Form(
                key: _formKey,
                autovalidateMode: _submitted.value
                    ? AutovalidateMode.onUserInteraction
                    : AutovalidateMode.disabled,
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AuthHeader(),
                      const SizedBox(height: TSizes.spaceBtwInputFields * 1.5),
                      Text(
                        "yourSpiritualPlannerAwaits".tr,
                        style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      AuthFooterText(
                        text: "newOnMuslimCalendarApp".tr,
                        actionText: "signUp".tr,
                        onActionPressed: () =>
                            Get.toNamed(AppRoutes.registerScreen),
                      ),
                      const SizedBox(height: TSizes.spaceBtwInputFields * 1.5),
                      AuthFormField(
                        label: "email".tr,
                        controller: emailController,
                        validator: _submitted.value
                            ? validationUtils.validateEmail
                            : (_) => null,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      AuthFormField(
                        label: "password".tr,
                        controller: passwordController,
                        validator: _submitted.value
                            ? validationUtils.validatePassword
                            : (_) => null,
                        isPassword: true,
                      ),
                      GestureDetector(
                        onTap: () {
                          Get.toNamed(AppRoutes.forgotPasswordScreen);
                        },
                        child: Align(
                            alignment: Alignment.centerRight,
                            child: Text("forgetPassword".tr)),
                      ),
                      const SizedBox(height: TSizes.spaceBtwInputFields * 2),
                      loginController.isLoading.value
                          ? const Center(
                              child: TCircularLoader(
                                foregroundColor: TColors.primary,
                                size: 34,
                              ),
                            )
                          : ActionButtonWidget(
                              backgroundColor: TColors.primary,
                              textColor: TColors.white,
                              title: "signIn".tr,
                              onPressed: () async {
                                _submitted.value = true;
                                // Wait for form to rebuild with new autovalidateMode
                                await Future.delayed(
                                    Duration(milliseconds: 50));

                                if (_formKey.currentState!.validate()) {
                                  await loginController.login(
                                    email: emailController.text,
                                    password: passwordController.text,
                                  );
                                }
                              },
                              controller: buttonController1,
                            ),
                      const SizedBox(height: 20),
                      //AuthSocialButtons(
                      // title: 'Sign In',
                      //onGooglePressed: _handleGoogleLogin,
                      //onApplePressed: _handleAppleLogin,
                      //),
                    ],
                  ),
                ),
              )),
        ),
      ),
    );
  }

  Future<void> _handleGoogleLogin() async {
    // Google login logic
  }

  Future<void> _handleAppleLogin() async {
    // Apple login logic
  }
}
