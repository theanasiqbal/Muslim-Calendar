import 'package:get/get.dart';
import 'package:muslim_calendar/services/analytics_service.dart';
import 'package:muslim_calendar/routes/app_routes.dart';

class NavController extends GetxController {
  var selectedIndex = 0.obs;

  @override
  void onReady() {
    super.onReady();
    // Fire CalendarTab analytics automatically when app loads
    AnalyticsService.trackScreen("Calendar Tab", screenClass: 'CalendarTab');
    // print('📊 Auto-logged CalendarTab on app launch');
  }

  void changeTab(int index) {
    print("Tab Changed $index");
    selectedIndex.value = index;

    // Log Firebase screen view for each tab
    switch (index) {
      case 0:
        AnalyticsService.trackScreen("Calendar Tab",
            screenClass: 'CalendarTab');
        break;
      case 1:
        AnalyticsService.trackScreen("Prayer Tab", screenClass: 'PrayerTab');
        break;
      case 2:
        AnalyticsService.trackScreen("Event Tab", screenClass: 'EventTab');
        break;
      case 3:
        AnalyticsService.trackScreen("Qibla Tab", screenClass: 'QiblaTab');
        break;
      case 4:
        AnalyticsService.trackScreen("More Tab", screenClass: 'MoreTab');
        break;
      default:
        break;
    }
  }

  void resetIndex() {
    selectedIndex.value = 0;
    print("Tab Changed ${selectedIndex.value}");
  }
}
