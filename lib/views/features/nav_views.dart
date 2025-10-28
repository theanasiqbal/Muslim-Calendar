import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:muslim_calendar/controllers/features/prayerController.dart';
import 'package:muslim_calendar/views/features/Calender/main_calendar.dart';
import 'package:muslim_calendar/views/features/More/moreScreen.dart';
import 'package:muslim_calendar/views/features/Prayer/prayerScreen.dart';
import 'package:muslim_calendar/views/features/Qibla/qiblaScreen.dart';
import '../../common/widgets/BottomNavBar.dart';
import '../../controllers/commonControllers/navController.dart';
import 'Event/createEventScreen.dart';

class NavViews extends StatelessWidget {
  NavViews({super.key});

  final NavController navController = Get.put(NavController());

  @override
  Widget build(BuildContext context) {
    // Initialize PrayerController here
    Get.put(PrayerController());

    final List<Widget> allScreens = [
      MainCalendar(), // 0
      const PrayerScreen(), // 1
      const CreateEventScreen(), // 2
      const QiblaScreen(), // 3
      MoreScreen(), // 4
    ];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Obx(() {
          final index = navController.selectedIndex.value;
          return allScreens[index];
        }),
      ),
      bottomNavigationBar: Obx(() {
        return navController.selectedIndex.value == 0
            ? CustomBottomNavBar()
            : const SizedBox.shrink();
      }),
    );
  }
}
