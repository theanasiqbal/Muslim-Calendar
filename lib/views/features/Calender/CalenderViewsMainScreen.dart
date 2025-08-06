import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:muslim_calendar/views/features/Calender/StackedCalendar.dart';
import 'package:muslim_calendar/views/features/Calender/yearlyCalender.dart';

import '../../../common/widgets/custom_app_bar.dart';
import '../../../common/widgets/viewTypeSelector.dart';
import '../../../controllers/commonControllers/ViewTypeController.dart';
import '../../../controllers/features/calenderController.dart';

class CalenderViewsMainScreen extends StatelessWidget {
  final ViewTypeController controller = Get.put(ViewTypeController());


  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: CustomAppBar(
            title: "1447",
            showLeading: false,
            onViewTypeTap: () {
              showViewTypeMenu(Get.context!);
            }),
        body: Obx(() {
          switch (controller.selectedViewType.value) {
            case "Compact":
              return Center(child: Text("Compact View"));
            case "Stacked":
              return const StackedCalendar(); // use your custom widget here
            case "Details":
              return Center(child: Text("Details View"));
            case "List":
            default:
              return YearlyCalendar();
          }
        }),
      ),
    );
  }
}
