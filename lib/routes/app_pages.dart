import 'package:get/get.dart';
import 'package:muslim_calendar/views/splash/splash_screen.dart';
import '../views/intro/location_permission_screen.dart';
import '../views/intro/islamic_belief_selection_screen.dart';
import '../views/intro/language_selection_screen.dart';
import 'app_routes.dart';

class AppPages {
  static final routes = [
    GetPage(
      name: AppRoutes.splashScreen,
      page: () =>  SplashScreen(),
    ),
    GetPage(
      name: AppRoutes.locationPermission,
      page: () => const LocationPermissionScreen(),
    ),
    GetPage(
      name: AppRoutes.islamicSchoolSelection,
      page: () =>  IslamicSchoolSelectionScreen(),
    ),
    GetPage(
      name: AppRoutes.languageSelection,
      page: () => const LanguageSelectionPage(),
    ),
  ];
}
