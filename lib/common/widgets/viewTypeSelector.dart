import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

import '../../controllers/view_controller/ViewTypeController.dart';
import '../../controllers/view_controller/view_type.dart';

showViewTypeMenu(BuildContext context) {
  showCupertinoModalPopup(
    context: context,
    builder: (_) => Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: const EdgeInsets.only(right: 85, top: 110, left: 40),
        child: ViewTypePopup(),
      ),
    ),
  );
  return "";
}

class ViewTypePopup extends StatelessWidget {
  final ViewTypeController controller = Get.put(ViewTypeController());

  @override
  Widget build(BuildContext context) {
    return CupertinoPopupSurface(
      isSurfacePainted: true,
      child: Material(
        borderRadius: BorderRadius.circular(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: CalendarFilterType.values.map((item) {
            final isSelected =
                controller.selectedView == item.viewType;
            final label = (item.displayName).toString().toLowerCase();
            return InkWell(
              onTap: () {
                controller.setViewType(item.viewType);
                Get.back();
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.grey.shade100 : Colors.transparent,
                ),
                child: Row(
                  children: [
                    // SVG icon as leading
                    SvgPicture.asset(
                      item.svgPath,
                      width: 20,
                      height: 20,
                      colorFilter: ColorFilter.mode(
                        isSelected ? Colors.black : Colors.grey,
                        BlendMode.srcIn,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        label.tr,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
