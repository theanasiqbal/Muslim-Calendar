import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:muslim_calendar/views/features/Calender/calenderScreen.dart';
import 'package:muslim_calendar/views/features/More/moreScreen.dart';
import 'package:muslim_calendar/views/features/Prayer/prayerScreen.dart';
import 'package:muslim_calendar/views/features/Qibla/qiblaScreen.dart';
import '../../common/widgets/BottomNavBar.dart';
import '../../controllers/commonControllers/NavigationController.dart';
import 'Calender/yearlyCalender.dart';

class HomeScreen extends StatelessWidget {
  final NavController controller = Get.put(NavController());

  final List<Widget> screens = [
    CalendarScreen(),
    const PrayerScreen(),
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
