// shared_widgets.dart
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:muslim_calendar/common/widgets/TIconSvg.dart';
import 'package:muslim_calendar/controllers/onBoardingControllers/language_controller.dart';
import 'package:muslim_calendar/models/custom_DropDownItemModel.dart';
import 'package:muslim_calendar/utils/constants/colors.dart';
import 'package:muslim_calendar/utils/constants/image_strings.dart';
import 'package:muslim_calendar/utils/constants/sizes.dart';
import '../../../utils/helpers/user_preference.dart';
import '../../../controllers/commonControllers/authHeaderController.dart';
import '../onBoarding/customFormField.dart';

// class AuthHeader extends StatelessWidget {
//   AuthHeader({super.key});

//   final authHeaderController = Get.put(AuthHeaderController());
//   final languageController = Get.put(LanguageController());

//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         // Logo with fixed width
//         SizedBox(
//           width: 40,
//           child: Image.asset(
//             TImages.lightAppLogo,
//             height: 40,
//           ),
//         ),

//         // Title with flexible space
//         Expanded(
//           child: Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 8),
//             child: Text(
//               "MUSLIM\nCALENDAR",
//               textAlign: TextAlign.start,
//               style: Theme.of(context).textTheme.bodyMedium!.copyWith(
//                     height: 1,
//                     fontSize: 14, // Reduced font size if needed
//                   ),
//               overflow: TextOverflow.ellipsis,
//             ),
//           ),
//         ),

//         // Right side buttons with flexible constraints
//         Flexible(
//           flex: 2,
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.end,
//             children: [
//               // Flexible(
//               //   child: _buildLocationButton(context),
//               // ),
//               //const SizedBox(width: 8),
//               Flexible(
//                 child: _buildLanguageDropdown(context, languageController),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }

class AuthHeader extends StatelessWidget {
  final bool isOtpHeader; // 👈 pass true for OTP screen

  AuthHeader({super.key, this.isOtpHeader = false});

  final authHeaderController = Get.put(AuthHeaderController());
  final languageController = Get.put(LanguageController());

  @override
  Widget build(BuildContext context) {
    if (isOtpHeader) {
      // OTP Screen Layout
      // Default Auth Header (login, register, etc.)

      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Back arrow with GestureDetector
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: const Icon(
              Icons.arrow_back,
              size: 20,
              color: TColors.primary,
            ),
          ),

          const SizedBox(
            width: 20,
          ),
          // Logo with fixed width
          Image.asset(
            TImages.lightAppLogo,
            height: 30,
          ),

          // Rest of your code remains the same...
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: Text(
                "MUSLIM\nCALENDAR",
                textAlign: TextAlign.start,
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                      height: 1,
                      fontSize: 12,
                    ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),

          Flexible(
            flex: 2,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Flexible(
                  child: _buildLanguageDropdown(context, languageController),
                ),
              ],
            ),
          ),
        ],
      );
    }

    // Default Auth Header (login, register, etc.)
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Logo with fixed width
        SizedBox(
          width: 40,
          child: Image.asset(
            TImages.lightAppLogo,
            height: 40,
          ),
        ),

        // Title with flexible space
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              "MUSLIM\nCALENDAR",
              textAlign: TextAlign.start,
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    height: 1,
                    fontSize: 14,
                  ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),

        // Right side: language dropdown
        Flexible(
          flex: 2,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Flexible(
                child: _buildLanguageDropdown(context, languageController),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLocationButton(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 120), // Added constraint
      decoration: BoxDecoration(
        color: TColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(width: 2, color: TColors.grey),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.4),
      child: Row(
        mainAxisSize: MainAxisSize.min, // Important: prevent row from expanding
        children: [
          const Icon(
            Icons.location_on,
            size: 14,
            color: TColors.primary,
          ),
          const SizedBox(width: 4),
          Expanded(
            // Wrap text in Expanded
            child: Obx(() {
              return Text(
                authHeaderController.cityName.value,
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .titleSmall!
                    .copyWith(fontSize: 10), // Reduced font size
                overflow: TextOverflow.ellipsis,
              );
            }),
          )
        ],
      ),
    );
  }

  Widget _buildLanguageDropdown(
      BuildContext context, LanguageController controller) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 100), // Added constraint
      decoration: BoxDecoration(
        color: TColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(width: 2, color: TColors.grey),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Obx(
        () => DropdownButtonHideUnderline(
          child: DropdownButton<DropdownItemModel>(
            isExpanded: true, // Important: makes dropdown respect constraints
            value: controller.languages.firstWhere(
              (item) => item.label == controller.selectedLanguage.value,
              orElse: () => controller.languages.first,
            ),
            items: controller.languages.map((DropdownItemModel item) {
              return DropdownMenuItem<DropdownItemModel>(
                value: item,
                child: Text(
                  item.label,
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall!
                      .copyWith(fontSize: 10), // Reduced font size
                  overflow: TextOverflow.ellipsis,
                ),
              );
            }).toList(),
            onChanged: (DropdownItemModel? newValue) {
              if (newValue != null) {
                UserPreferencesUtils.setLanguage(newValue.label);
                controller.setLanguage(value: newValue.label);
              }
            },
            isDense: true,
            iconSize: 14, // Reduced icon size
            style: const TextStyle(color: Colors.black, fontSize: 10),
            dropdownColor: Colors.white,
            elevation: 1,
          ),
        ),
      ),
    );
  }
}

class AuthFormField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final bool isPassword;
  final TextInputType? keyboardType;
  final void Function(String)? onChanged; // 👈 Added this parameter

  const AuthFormField({
    super.key,
    required this.label,
    required this.controller,
    required this.validator,
    this.isPassword = false,
    this.keyboardType,
    this.onChanged, // 👈 Added this parameter
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        const SizedBox(height: 6),
        CustomFormField(
          isPassword: isPassword,
          color: TColors.primary.withValues(alpha: .2),
          controller: controller,
          labelText: '',
          keyboardType: keyboardType ?? TextInputType.text,
          validator: validator,
          maxLines: 1,
          onChanged: onChanged, // 👈 Added this line
        ),
        const SizedBox(height: TSizes.spaceBtwInputFields),
      ],
    );
  }
}

class AuthSocialButtons extends StatelessWidget {
  final String title;
  final VoidCallback? onGooglePressed;
  final VoidCallback? onApplePressed;

  const AuthSocialButtons({
    super.key,
    required this.title,
    this.onGooglePressed,
    this.onApplePressed,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Center(
          child: Text(
            'Or $title with',
            style: const TextStyle(color: Colors.grey),
          ),
        ),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              //  _buildSocialButton(
              //   context: context,
              //  iconPath: 'assets/icons/icon_google.svg',
              //label: 'Google',
              //onPressed: onGooglePressed,
              //),
              //const SizedBox(width: TSizes.spaceBtwInputFields),
              // _buildSocialButton(
              //  context: context,
              //  iconPath: 'assets/icons/icon_apple.svg',
              // label: 'Apple',
              // onPressed: onApplePressed,
              // ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSocialButton({
    required BuildContext context,
    required String iconPath,
    required String label,
    VoidCallback? onPressed,
  }) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Colors.grey),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            TIconSvg.buildSvgPicture(src: iconPath),
            const SizedBox(width: 10),
            Text(
              label,
              style:
                  Theme.of(context).textTheme.titleMedium!.copyWith(height: 1),
            ),
          ],
        ),
      ),
    );
  }
}

class AuthFooterText extends StatelessWidget {
  final String text;
  final String actionText;
  final VoidCallback onActionPressed;

  const AuthFooterText({
    super.key,
    required this.text,
    required this.actionText,
    required this.onActionPressed,
  });

  @override
  Widget build(BuildContext context) {
    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        text: text,
        style: Theme.of(context).textTheme.titleSmall!.copyWith(fontSize: 12),
        children: <TextSpan>[
          TextSpan(
            text: actionText,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              decoration: TextDecoration.underline,
            ),
            recognizer: TapGestureRecognizer()..onTap = onActionPressed,
          ),
        ],
      ),
    );
  }
}
