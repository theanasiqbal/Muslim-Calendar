import 'package:flutter/material.dart';
import '../../../services/analytics_service.dart';
import 'package:get/get.dart';
import 'package:muslim_calendar/controllers/features/calenderController.dart';
import 'package:muslim_calendar/views/features/Calender/ListCalendarScreen.dart';
import 'package:muslim_calendar/views/features/Calender/StackedCalendar.dart';
import 'package:muslim_calendar/views/features/Calender/compact_main_calender.dart';
import 'package:muslim_calendar/views/features/Calender/compact_testing_screen.dart';
import 'package:muslim_calendar/views/features/Calender/yearlyCalender.dart';

import '../../../controllers/commonControllers/ViewTypeController.dart';
import '../../../controllers/commonControllers/hijri_adjustment_controller.dart';
import '../../../controllers/commonControllers/islamic_events_package_controller.dart';
import '../../../controllers/features/event_controller/eventController.dart';
import 'DetailedCalendar.dart';

class CalenderViewsMainScreen extends StatelessWidget {
  final ViewTypeController controller = Get.put(ViewTypeController());
  final IslamicEventsController islamicEventsController =
      Get.put(IslamicEventsController(), permanent: true);
  final EventController eventController =
      Get.put(EventController(), permanent: true);
  final HijriAdjustmentController hijriAdjustmentController =
      Get.put(HijriAdjustmentController(), permanent: true);
  final HijriCalendarController hijriCalendarController =
      Get.put(HijriCalendarController(), permanent: true);

  @override
  Widget build(BuildContext context) {
    AnalyticsService.trackScreen("CalendarScreen");
    eventController.getEvents();
    eventController.getReminders();

    return Scaffold(
      body: SafeArea(
        child: Obx(() {
          switch (controller.selectedViewType.value) {
            case "Compact":
              return const CompactMainCalendar();
            case "Stacked":
              return const StackedCalendar();
            case "Details":
              return const DetailedCalendar();
            case "List":
              return const Listcalendarscreen();
            default:
              return const YearlyCalendar();
          }
        }),
      ),
    );
  }
}
