import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/commonControllers/ViewTypeController.dart';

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
          children: controller.viewTypes.map((item) {
            final isSelected = controller.selectedViewType.value == item['label'];
            return InkWell(
              onTap: () {
                controller.setViewType(item['label']);
                Get.back();
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.grey.shade100 : Colors.transparent,
                ),
                child: Row(
                  children: [
                    if (isSelected)
                      const Icon(CupertinoIcons.check_mark, size: 18)
                    else
                      const SizedBox(width: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        item['label'],
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ),
                    Icon(item['icon'], size: 20),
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


