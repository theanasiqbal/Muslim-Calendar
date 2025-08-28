class ApiConstants {
  static const String baseUrl = 'https://kind-asp-obviously.ngrok-free.app';
  // static const String basePayments = '$baseUrl/payments/';

  // PaymentGateway Mode set it to test or live.
  // static const String paymentGateWayMode = 'test';

  // Authentication Endpoints
  static const String subAuthUrl = '/user/auth';

  static const String register = '$baseUrl$subAuthUrl/register';
  static const String login = '$baseUrl$subAuthUrl/login';
  static const String verifyOtp = '$baseUrl$subAuthUrl/verify-email';
  static const String logout = '$baseUrl$subAuthUrl/logout';

  static const String hijriAdjustment =
      "https://dev.muslimcalendar.app/user/calendar/add-offset";
}
