import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:muslim_calendar/views/features/Calender/yearlyCalender.dart';

import '../../routes/app_routes.dart';

// class ViewTypeController extends GetxController {
//   final List<Map<String, dynamic>> viewTypes = [
//     {'label': 'Compact', 'icon': CupertinoIcons.rectangle_3_offgrid},
//     {'label': 'Stacked', 'icon': CupertinoIcons.rectangle_split_3x1},
//     {'label': 'Details', 'icon': CupertinoIcons.rectangle_split_3x3},
//     {'label': 'List', 'icon': CupertinoIcons.list_bullet},
//   ];

//   var selectedViewType = 'Compact'.obs;

//   void setViewType(String value) {
//     selectedViewType.value = value;
//   }
// }

class ViewTypeController extends GetxController {
  final List<Map<String, dynamic>> viewTypes = [
    {
      'label': 'Compact',
      'icon': CupertinoIcons.rectangle_3_offgrid,
      'svg': 'assets/icons/compactview.svg'
    },
    {
      'label': 'Stacked',
      'icon': CupertinoIcons.rectangle_split_3x1,
      'svg': 'assets/icons/stackedview.svg'
    },
    {
      'label': 'Details',
      'icon': CupertinoIcons.rectangle_split_3x3,
      'svg': 'assets/icons/detailsview.svg'
    },
    {
      'label': 'List',
      'icon': CupertinoIcons.list_bullet,
      'svg': 'assets/icons/listview.svg'
    },
  ];

  var selectedViewType = 'Compact'.obs;

  void setViewType(String value) {
    selectedViewType.value = value;
  }

  // Add this method to get current SVG icon
  String getCurrentSvgIcon() {
    final currentType = viewTypes.firstWhere(
      (type) => type['label'] == selectedViewType.value,
      orElse: () => viewTypes.first,
    );
    return currentType['svg'];
  }
}
