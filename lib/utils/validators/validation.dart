class ValidationUtils {
  // Regex patterns for validation
  static final RegExp titleRegExp = RegExp(r'^[a-zA-Z0-9\s\-_,.]{3,100}$');
  static final RegExp locationRegExp = RegExp(r'^[a-zA-Z0-9\s\-,.]{5,200}$');
  static final RegExp tagRegExp = RegExp(r'^[a-zA-Z0-9\s\-_#]{0,30}$');
  static final RegExp notesRegExp = RegExp(r'^[\s\S]{0,1000}$');

  ///  OTP Validation
  String? validateOtp(String? value) {
    if (value == null || value.isEmpty) {
      return 'OTP cannot be empty';
    }
    if (value.length != 4) {
      return 'Please enter a valid 4-digit OTP';
    }
    if (!RegExp(r'^[0-9]+$').hasMatch(value)) {
      return 'OTP must contain only digits';
    }
    return null; // Passed validation
  }

  // Validate Full Name
  String? validateFullName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your full name';
    }
    // Regex for full name (allows letters and spaces)
    if (!RegExp(r'^[a-zA-Z ]+$').hasMatch(value)) {
      return 'Full name can only contain letters and spaces';
    }
    return null;
  }

  // Validate Phone Number
  String? validatePhoneNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your phone number';
    }
    // Regex for phone number (10 digits)
    if (!RegExp(r'^[0-9]{10}$').hasMatch(value)) {
      return 'Phone number must be 10 digits';
    }
    return null;
  }

  // Validate Email
  String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your email';
    }
    // Regex for email validation
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  String? validateRepeat(String? value) {
    if (value == null || value.isEmpty) {
      return 'Enter End Repeat';
    }
    // Regex for full name (allows letters and spaces)
    if (!RegExp(r'^[a-zA-Z ]+$').hasMatch(value)) {
      return 'End Repeat can only contain letters and spaces';
    }
    return null;
  }

  // Validate Password
  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your password';
    }
    // Regex for password (at least 8 characters, 1 uppercase, 1 lowercase, 1 number)
    if (!RegExp(r'^(?=.*[A-Z])(?=.*[a-z])(?=.*\d).{8,}$').hasMatch(value)) {
      return 'Password must be at least 8 characters long and include 1 uppercase, 1 lowercase, and 1 number';
    }
    return null;
  }

  String? validateLoginPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your password';
    }
    // Regex for password (at least 6 characters, 1 uppercase, 1 lowercase, 1 number)
    return null;
  }

  // Validate Confirm Password
  String? validateConfirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    // Check if the password and confirm password match
    if (value != password) {
      return 'Passwords do not match';
    }
    return null;
  }

  String? validateTitle(String? value, {required String contextTitle}) {
    if (value == null || value.isEmpty) {
      return '$contextTitle title is required';
    }
    if (!titleRegExp.hasMatch(value)) {
      return '$contextTitle title must be 3-100 characters '
          '(letters, numbers, spaces, -_,.)';
    }
    return null;
  }


  String? validateLocation(String? value) {
    if (value == null || value.isEmpty) {
      return 'Location is required';
    }
    if (!locationRegExp.hasMatch(value)) {
      return 'Enter a valid location (5-200 characters)';
    }
    return null;
  }

  String? validateTag(String? value) {
    if (value != null && value.isNotEmpty && !tagRegExp.hasMatch(value)) {
      return 'Tag can only contain alphanumeric characters, spaces, -_# (max 30)';
    }
    return null;
  }

  String? validateNotes(String? value) {
    if (value != null && !notesRegExp.hasMatch(value)) {
      return 'Notes cannot exceed 1000 characters';
    }
    return null;
  }
}
