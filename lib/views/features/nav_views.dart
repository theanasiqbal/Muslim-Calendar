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

  final List<Widget> screens = [
    CalenderViewsMainScreen(),
    const PrayerScreen(),
    CreateEventScreen(),
    const QiblaScreen(),
    const MoreScreen()
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() => screens[controller.selectedIndex.value]),
      bottomNavigationBar: CustomBottomNavBar(),
    );
  }
}
