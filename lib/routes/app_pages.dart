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
import '../common/widgets/BottomNavBar.dart';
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
    ),
    GetPage(
      name: AppRoutes.loginScreen,
      page: () => LoginScreen(),
    ),
    GetPage(
      name: AppRoutes.registerScreen,
      page: () => RegisterScreen(),
    ),
    GetPage(
      name: AppRoutes.otpScreen,
      page: () => OtpScreen(),
    ),
    GetPage(
      name: AppRoutes.forgotPasswordScreen,
      page: () => ForgotPassword(),
    ),
    GetPage(
      name: AppRoutes.resetPassword,
      page: () => ResetPassword(),
    ),
    GetPage(
      name: AppRoutes.locationPermission,
      page: () => const LocationPermissionScreen(),
    ),
    GetPage(
      name: AppRoutes.islamicSchoolSelection,
      page: () => IslamicSchoolSelectionScreen(),
    ),
    GetPage(
      name: AppRoutes.languageSelection,
      page: () => const LanguageSelectionPage(),
    ),
    GetPage(
      name: AppRoutes.navViews,
      page: () => NavViews(),
    ),
    GetPage(
      name: AppRoutes.mainCalendarView,
      page: () => CalenderViewsMainScreen(),
    ),
    GetPage(
      name: AppRoutes.yearlyCalendar,
      page: () => YearlyCalendar(),
    ),
    GetPage(
      name: AppRoutes.stackedCalendar,
      page: () => const StackedCalendar(),
    ),
    GetPage(
      name: AppRoutes.prayer,
      page: () => const PrayerScreen(),
    ),
    GetPage(
      name: AppRoutes.prayerSettings,
      page: () => PrayerSettingScreen(),
    ),
    GetPage(
      name: AppRoutes.qibla,
      page: () => const QiblaScreen(),
    ),
    GetPage(
      name: AppRoutes.more,
      page: () => MoreScreen(),
    ),
    GetPage(
      name: AppRoutes.searchResults,
      page: () => const SearchResultsScreen(),
    ),
  ];
}
