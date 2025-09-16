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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Obx(
            () {
              return Form(
                key: _formKey,
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AuthHeader(),
                      const SizedBox(height: TSizes.spaceBtwInputFields * 1.5),
                      const Text(
                        'Your spiritual planner awaits, Sign In to continue.',
                        style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.bold),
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
                      GestureDetector(
                        onTap: () {
                          Get.toNamed(AppRoutes.forgotPasswordScreen);
                        },
                        child: const Align(
                            alignment: Alignment.centerRight,
                            child: Text("Forgot Password?")),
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
                              title: 'Sign In',
                              onPressed: () async {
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
              );
            },
          ),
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
