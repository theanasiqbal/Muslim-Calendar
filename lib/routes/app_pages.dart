import 'package:get/get.dart';
import 'package:muslim_calendar/views/features/HomeScreen.dart';
import 'package:muslim_calendar/views/splash/splash_screen.dart';
import '../common/widgets/BottomNavBar.dart';
import '../views/onBoarding/location_permission_screen.dart';
import '../views/onBoarding/islamic_belief_selection_screen.dart';
import '../views/onBoarding/language_selection_screen.dart';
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
    GetPage(
      name: AppRoutes.bottomNavbar,
      page: () => HomeScreen(),
    ),
  ];
}
