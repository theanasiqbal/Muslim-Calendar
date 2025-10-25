// register_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:muslim_calendar/common/widgets/ActionButtonWidget.dart';
import 'package:muslim_calendar/common/widgets/customSnackbar.dart';
import 'package:muslim_calendar/utils/validators/validation.dart';
import 'package:muslim_calendar/utils/constants/colors.dart';
import 'package:muslim_calendar/utils/constants/sizes.dart';
import 'package:country_picker/country_picker.dart';
import '../../common/widgets/auth/shared_widgets.dart';
import '../../common/widgets/customDropDrown.dart';
import '../../controllers/commonControllers/ActionButtonController.dart';
import '../../controllers/features/auth/registerController.dart';
import '../../controllers/commonControllers/CoutryController.dart';
import '../../utils/loaders/circular_loader.dart';

class RegisterScreen extends StatelessWidget {
  RegisterScreen({super.key});
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final ValidationUtils validationUtils = ValidationUtils();

  final buttonController1 =
      Get.put(ActionButtonController(), tag: 'registerBtn');

  final registerController = Get.put(RegisterController());
  final CountryController controller = Get.put(CountryController());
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
                        "createYourAccount".tr,
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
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
                        validator: _submitted.value
                            ? validationUtils.validateFullName
                            : (_) => null,
                      ),
                      AuthFormField(
                        label: "email".tr,
                        controller: emailController,
                        validator: _submitted.value
                            ? validationUtils.validateEmail
                            : (_) => null,
                        keyboardType: TextInputType.emailAddress,
                      ),

                      // Country Dropdown
                      Text(
                        "country".tr,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 8),
                      FormField<String>(
                        validator: (_) => _submitted.value
                            ? validationUtils.validateCountry(
                                controller.selectedCountry.value)
                            : null,
                        builder: (field) => Obx(() {
                          final country = controller.selectedCountry.value;

                          return InputDecorator(
                            isEmpty: country.isEmpty,
                            decoration: InputDecoration(
                              errorText: field.errorText,
                              contentPadding: const EdgeInsets.symmetric(
                                  vertical: 16, horizontal: 12),
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide(width: 2.0)),
                              filled: true,
                              fillColor: TColors.primary.withValues(alpha: .2),
                            ),
                            child: GestureDetector(
                              onTap: () {
                                showCountryPicker(
                                  context: field.context,
                                  showPhoneCode: false,
                                  onSelect: (Country country) {
                                    controller.setCountry(
                                      value:
                                          '${country.flagEmoji}  ${country.name}',
                                      rawName: country.name,
                                    );
                                    field.didChange(country.name);
                                    if (_submitted.value) {
                                      field.validate();
                                    }
                                  },
                                  countryListTheme: CountryListThemeData(
                                    borderRadius: const BorderRadius.only(
                                      topLeft: Radius.circular(30),
                                      topRight: Radius.circular(30),
                                    ),
                                    inputDecoration: InputDecoration(
                                      labelText: "search".tr,
                                      hintText: "startTypingToSearch".tr,
                                      prefixIcon: const Icon(Icons.search),
                                      border: OutlineInputBorder(
                                        borderSide: BorderSide(
                                            color: TColors.primary
                                                .withOpacity(0.4),
                                            width: 2.0),
                                      ),
                                    ),
                                    searchTextStyle:
                                        const TextStyle(fontSize: 16),
                                  ),
                                );
                              },
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      country.isEmpty
                                          ? 'selectCountry'.tr
                                          : country,
                                      style: Theme.of(field.context)
                                          .textTheme
                                          .bodyMedium!
                                          .copyWith(
                                            color: country.isEmpty
                                                ? Colors.grey
                                                : Colors.black,
                                          ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const Icon(Icons.arrow_drop_down,
                                      color: Colors.grey),
                                ],
                              ),
                            ),
                          );
                        }),
                      ),

                      const SizedBox(height: TSizes.spaceBtwInputFields),
                      AuthFormField(
                        label: "password".tr,
                        controller: passwordController,
                        validator: _submitted.value
                            ? validationUtils.validatePassword
                            : (_) => null,
                        isPassword: true,
                      ),
                      const SizedBox(height: TSizes.spaceBtwInputFields * 2),
                      Obx(() => registerController.isLoading.value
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
                                _submitted.value = true;
                                if (_formKey.currentState!.validate()) {
                                  await registerController.register(
                                    email: emailController.text,
                                    name: nameController.text,
                                    password: passwordController.text,
                                  );
                                }
                              },
                              controller: buttonController1,
                            )),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              )),
        ),
      ),
    );
  }
}
