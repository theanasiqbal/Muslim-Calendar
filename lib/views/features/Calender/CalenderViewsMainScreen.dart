import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:muslim_calendar/views/features/Calender/ListCalendarScreen.dart';
import 'package:muslim_calendar/views/features/Calender/StackedCalendar.dart';
import 'package:muslim_calendar/views/features/Calender/compact_main_calender.dart';
import 'package:muslim_calendar/views/features/Calender/yearlyCalender.dart';

import '../../../common/widgets/custom_app_bar.dart';
import '../../../common/widgets/viewTypeSelector.dart';
import '../../../controllers/commonControllers/ViewTypeController.dart';
import '../../../controllers/commonControllers/islamic_events_package_controller.dart';
import '../../../controllers/features/calenderController.dart';
import 'DetailedCalendar.dart';

class CalenderViewsMainScreen extends StatelessWidget {
  final ViewTypeController controller = Get.put(ViewTypeController());
  final IslamicEventsController islamicEventsController =
      Get.put(IslamicEventsController(), permanent: true); // ✅ Init here

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Obx(() {
          switch (controller.selectedViewType.value) {
            case "Compact":
              // return CompactCalendar();
              return const CompactMainCalendar();

            case "Stacked":
              return const StackedCalendar(); // use your custom widget here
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
