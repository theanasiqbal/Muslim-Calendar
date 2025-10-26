import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:muslim_calendar/controllers/view_controller/view_type.dart';

class ViewTypeController extends GetxController {
  final selectedView = ViewType.COMPACT.obs;

  void setViewType(ViewType value) {
    selectedView.value = value;
  }


  String getCurrentSvgIcon() {
    final currentType = CalendarFilterType.values.firstWhere(
      (type) => type.viewType == selectedView.value,
    );
    return currentType.svgPath;
  }
}
