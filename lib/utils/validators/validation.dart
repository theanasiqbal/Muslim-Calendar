import 'package:get/utils.dart';

class ValidationUtils {
  // Regex patterns for validation
  static final RegExp titleRegExp = RegExp(r'^[a-zA-Z0-9\s\-_,.]{3,100}$');
  static final RegExp locationRegExp = RegExp(r'^[a-zA-Z0-9\s\-,.]{5,200}$');
  static final RegExp tagRegExp = RegExp(r'^[a-zA-Z0-9\s\-_#]{0,30}$');
  static final RegExp notesRegExp = RegExp(r'^[\s\S]{0,1000}$');

  ///  OTP Validation
  String? validateOtp(String? value) {
    if (value == null || value.isEmpty) {
      return 'otpCannotBeEmpty'.tr;
    }
    if (value.length != 4) {
      return "pleaseEnterValidOtp".tr;
    }
    if (!RegExp(r'^[0-9]+$').hasMatch(value)) {
      return 'otpDigitsOnly'.tr;
    }
    return null; // Passed validation
  }

  // Validate Full Name
  String? validateFullName(String? value) {
    if (value == null || value.isEmpty) {
      return 'pleaseEnterYourFullName'.tr;
    }
    // Regex for full name (allows letters and spaces)
    if (!RegExp(r'^[a-zA-Z ]+$').hasMatch(value)) {
      return 'fullNameLettersOnly'.tr;
    }
    return null;
  }

  // Validate Phone Number
  String? validatePhoneNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'pleaseEnterYourPhoneNumber'.tr;
    }
    // Regex for phone number (10 digits)
    if (!RegExp(r'^[0-9]{10}$').hasMatch(value)) {
      return 'phoneNumberTenDigits'.tr;
    }
    return null;
  }

  // Validate Email
  String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'pleaseEnterYourEmail'.tr;
    }
    // Regex for email validation
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
      return 'validEmailAddress'.tr;
    }
    return null;
  }

  String? validateCountry(String? value) {
    if (value == null || value.isEmpty) {
      return 'pleaseSelectCountry'.tr;
    }

    return null;
  }

  String? validateRepeat(String? value) {
    if (value == null || value.isEmpty) {
      return 'enterEndRepeat'.tr;
    }
    // Regex for full name (allows letters and spaces)
    if (!RegExp(r'^[a-zA-Z ]+$').hasMatch(value)) {
      return 'endRepeatLettersOnly'.tr;
    }
    return null;
  }

  // Validate Password
  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'pleaseEnterYourPassword'.tr;
    }
    // Regex for password (at least 8 characters, 1 uppercase, 1 lowercase, 1 number)
    if (!RegExp(r'^(?=.*[A-Z])(?=.*[a-z])(?=.*\d).{8,}$').hasMatch(value)) {
      return 'passwordRequirements'.tr;
    }
    return null;
  }

  String? validateLoginPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'pleaseEnterYourPassword'.tr;
    }
    // Regex for password (at least 6 characters, 1 uppercase, 1 lowercase, 1 number)
    return null;
  }

  // Validate Confirm Password
  String? validateConfirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'pleaseConfirmYourPassword'.tr;
    }
    // Check if the password and confirm password match
    if (value != password) {
      return 'passwordsDoNotMatch'.tr;
    }
    return null;
  }

  String? validateTitle(String? value, {required String contextTitle}) {
    if (value == null || value.isEmpty) {
      return '$contextTitle ${'titleIsRequired'.tr}';
    }
    if (!titleRegExp.hasMatch(value)) {
      return '$contextTitle ${'titleFormat'.tr}';
    }
    return null;
  }

  String? validateLocation(String? value) {
    if (value == null || value.isEmpty) {
      return 'locationIsRequired'.tr;
    }
    if (!locationRegExp.hasMatch(value)) {
      return 'validLocation'.tr;
    }
    return null;
  }

  String? validateTag(String? value) {
    if (value != null && value.isNotEmpty && !tagRegExp.hasMatch(value)) {
      return 'invalidTag'.tr;
    }
    return null;
  }

  String? validateNotes(String? value) {
    if (value != null && !notesRegExp.hasMatch(value)) {
      return 'notesTooLong'.tr;
    }
    return null;
  }
}
