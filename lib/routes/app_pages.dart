import 'package:get/get.dart';
import 'package:muslim_calendar/views/auth/forgotPassword.dart';
import 'package:muslim_calendar/views/auth/otp.dart';
import 'package:muslim_calendar/views/auth/register.dart';
import 'package:muslim_calendar/views/auth/resetPassword.dart';
import 'package:muslim_calendar/views/features/Calender/CalenderViewsMainScreen.dart';
import 'package:muslim_calendar/views/features/Calender/yearlyCalender.dart';
import 'package:muslim_calendar/views/features/Prayer/prayerSettingScreen.dart';
import 'package:muslim_calendar/views/features/nav_views.dart';
import 'package:muslim_calendar/views/onBoarding/splash_screen.dart';
import '../middlewares/analytics_middleware.dart';
import '../views/auth/login.dart';
import '../views/features/Calender/StackedCalendar.dart';
import '../views/features/Calender/search_results_screen.dart';
import '../views/features/More/moreScreen.dart';
import '../views/features/Prayer/prayerScreen.dart';
import '../views/features/Qibla/qiblaScreen.dart';
import '../views/onBoarding/location_permission_screen.dart';
import '../views/onBoarding/islamic_belief_selection_screen.dart';
import '../views/onBoarding/language_selection_screen.dart';
import 'app_routes.dart';

class AppPages {
  static final routes = [
    GetPage(
      name: AppRoutes.splashScreen,
      page: () => SplashScreen(),
      middlewares: [AnalyticsMiddleware(screenClass: 'SplashScreen')],
    ),
    GetPage(
      name: AppRoutes.loginScreen,
      page: () => LoginScreen(),
      middlewares: [AnalyticsMiddleware(screenClass: 'LoginScreen')],
    ),
    GetPage(
      name: AppRoutes.registerScreen,
      page: () => RegisterScreen(),
      middlewares: [AnalyticsMiddleware(screenClass: 'RegisterScreen')],
    ),
    GetPage(
      name: AppRoutes.otpScreen,
      page: () => OtpScreen(),
      middlewares: [AnalyticsMiddleware(screenClass: 'OtpScreen')],
    ),
    GetPage(
      name: AppRoutes.forgotPasswordScreen,
      page: () => ForgotPassword(),
      middlewares: [AnalyticsMiddleware(screenClass: 'ForgotPasswordScreen')],
    ),
    GetPage(
      name: AppRoutes.resetPassword,
      page: () => ResetPassword(),
      middlewares: [AnalyticsMiddleware(screenClass: 'ResetPasswordScreen')],
    ),
    GetPage(
      name: AppRoutes.locationPermission,
      page: () => const LocationPermissionScreen(),
      middlewares: [
        AnalyticsMiddleware(screenClass: 'LocationPermissionScreen')
      ],
    ),
    GetPage(
      name: AppRoutes.islamicSchoolSelection,
      page: () => IslamicSchoolSelectionScreen(),
      middlewares: [
        AnalyticsMiddleware(screenClass: 'IslamicSchoolSelectionScreen')
      ],
    ),
    GetPage(
      name: AppRoutes.languageSelection,
      page: () => const LanguageSelectionPage(),
      middlewares: [
        AnalyticsMiddleware(screenClass: 'LanguageSelectionScreen')
      ],
    ),
    GetPage(
      name: AppRoutes.navViews,
      page: () => NavViews(),
      // middlewares: [AnalyticsMiddleware(screenClass: 'NavViews')],
    ),
    GetPage(
      name: AppRoutes.mainCalendarView,
      page: () => CalenderViewsMainScreen(),
      middlewares: [
        AnalyticsMiddleware(screenClass: 'CalendarViewsMainScreen')
      ],
    ),
    GetPage(
      name: AppRoutes.yearlyCalendar,
      page: () => YearlyCalendar(),
      middlewares: [AnalyticsMiddleware(screenClass: 'YearlyCalendarScreen')],
    ),
    GetPage(
      name: AppRoutes.stackedCalendar,
      page: () => const StackedCalendar(),
      middlewares: [AnalyticsMiddleware(screenClass: 'StackedCalendarScreen')],
    ),
    GetPage(
      name: AppRoutes.prayer,
      page: () => const PrayerScreen(),
      middlewares: [AnalyticsMiddleware(screenClass: 'PrayerScreen')],
    ),
    GetPage(
      name: AppRoutes.prayerSettings,
      page: () => PrayerSettingScreen(),
      middlewares: [AnalyticsMiddleware(screenClass: 'PrayerSettingScreen')],
    ),
    GetPage(
      name: AppRoutes.qibla,
      page: () => const QiblaScreen(),
      middlewares: [AnalyticsMiddleware(screenClass: 'QiblaScreen')],
    ),
    GetPage(
      name: AppRoutes.more,
      page: () => MoreScreen(),
      middlewares: [AnalyticsMiddleware(screenClass: 'MoreScreen')],
    ),
    GetPage(
      name: AppRoutes.searchResults,
      page: () => const SearchResultsScreen(),
      middlewares: [AnalyticsMiddleware(screenClass: 'SearchResultsScreen')],
    ),
  ];
}
