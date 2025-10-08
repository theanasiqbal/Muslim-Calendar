class ApiConstants {
  static const String baseUrl = 'https://dev.muslimcalendar.app';
  // static const String baseUrl = 'https://api.muslimcalendar.app';
  // static const String basePayments = '$baseUrl/payments/';

  // PaymentGateway Mode set it to test or live.
  // static const String paymentGateWayMode = 'test';

  // Authentication Endpoints
  static const String subAuthUrl = '/user/auth';

  static const String register = '$baseUrl$subAuthUrl/register';
  static const String login = '$baseUrl$subAuthUrl/login';
  static const String verifyOtp = '$baseUrl$subAuthUrl/verify-otp';
  static const String logout = '$baseUrl$subAuthUrl/logout';
  static const String forgotPassword = '$baseUrl$subAuthUrl/forgot-password';
  static const String resetPassword = '$baseUrl$subAuthUrl/reset-password';
  static const String resetOtp = '$baseUrl$subAuthUrl/resend-otp';

  // Event API
  static const String subEventUrl = '/user/event';
  static const String createEvent = '$baseUrl$subEventUrl/create';
  static const String getEvents = '$baseUrl/user/event/get-events';
  static const String updateEvent = '$baseUrl/user/event';
  static const String deleteEvent = '$baseUrl/user/eventevent';

  // Reminder API
  static const String subReminderUrl = '/user/reminder';
  static const String createReminder = '$baseUrl$subReminderUrl/create';
  static const String getReminders = '$baseUrl/user/reminder/get-reminders';

  static const String updateReminder = '$baseUrl/user/reminder';
  static const String deleteReminder = '$baseUrl/user/reminder';

  static const String hijriAdjustment = "$baseUrl/public/register-device";
  static const String calendarCorrection = "$baseUrl/public/add-offset";

  static const String updateProfile = "$baseUrl/user/profile";

  static const String changePassword = "$baseUrl/user/update-password";
  static const String deleteAccount = "$baseUrl/user";
}
