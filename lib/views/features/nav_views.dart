import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:muslim_calendar/views/features/Calender/StackedCalendar.dart';
import 'package:muslim_calendar/views/features/More/moreScreen.dart';
import 'package:muslim_calendar/views/features/Prayer/prayerScreen.dart';
import 'package:muslim_calendar/views/features/Qibla/qiblaScreen.dart';
import '../../common/widgets/BottomNavBar.dart';
import '../../controllers/commonControllers/navController.dart';
import 'Calender/CalenderViewsMainScreen.dart';
import 'Calender/yearlyCalender.dart';
import 'Event/createEventScreen.dart';

class NavViews extends StatelessWidget {
  final NavController controller = Get.put(NavController());

  // Only the screens we want to persist
  final List<Widget> persistentScreens = [
    CalenderViewsMainScreen(), // 0
    const PrayerScreen(), // 1
  ];

  // All screens in order
  final List<Widget> allScreens = [
    CalenderViewsMainScreen(), // 0
    const PrayerScreen(), // 1
    const CreateEventScreen(), // 2
    const QiblaScreen(), // 3
    MoreScreen(), // 4
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Obx(() {
          final index = controller.selectedIndex.value;

          // Only keep MainCalendar & PrayerScreen alive
          if (index == 0 || index == 1) {
            return IndexedStack(
              index: index,
              children: persistentScreens,
            );
          }

          // Rebuild other screens (Qibla, CreateEvent, More)
          return allScreens[index];
        }),
      ),
      bottomNavigationBar: Obx(() {
        return controller.selectedIndex.value == 0
            ? CustomBottomNavBar()
            : const SizedBox.shrink();
      }),
    );
  }
}
