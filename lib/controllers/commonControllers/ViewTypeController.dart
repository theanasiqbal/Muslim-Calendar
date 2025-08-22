import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:muslim_calendar/views/features/Calender/yearlyCalender.dart';

import '../../routes/app_routes.dart';

class ViewTypeController extends GetxController {
  final List<Map<String, dynamic>> viewTypes = [
    {'label': 'Compact', 'icon': CupertinoIcons.rectangle_3_offgrid},
    {'label': 'Stacked', 'icon': CupertinoIcons.rectangle_split_3x1},
    {'label': 'Details', 'icon': CupertinoIcons.rectangle_split_3x3},
    {'label': 'List', 'icon': CupertinoIcons.list_bullet},
  ];

  var selectedViewType = 'Stacked'.obs;

  void setViewType(String value) {
    selectedViewType.value = value;
  }
}
