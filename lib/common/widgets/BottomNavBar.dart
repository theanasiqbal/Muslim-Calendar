// import 'package:flutter/material.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:get/get.dart';
// import 'package:muslim_calendar/utils/constants/colors.dart';
// import 'package:muslim_calendar/utils/device/device_utility.dart';

// import '../../controllers/commonControllers/navController.dart';

// class CustomBottomNavBar extends StatelessWidget {
//   final NavController controller = Get.put(NavController());

//   CustomBottomNavBar({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Obx(() => SizedBox(
//           height: 90, // ensures room for floating button
//           child: Stack(
//             clipBehavior: Clip.none,
//             children: [
//               // Bottom navigation bar
//               Container(
//                 height: 90,
//                 decoration: const BoxDecoration(
//                   color: Colors.white,
//                   boxShadow: [BoxShadow(blurRadius: 4, color: Colors.black12)],
//                 ),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceAround,
//                   children: [
//                     _buildNavItem('solar-calendar.svg', 'Calendar', 0),
//                     _buildNavItem('prayer-times.svg', 'Prayers', 1),
//                     const SizedBox(width: 60), // space for floating button
//                     _buildNavItem('kaaba.svg', 'Qibla', 3),
//                     _buildNavItem('clipboard-more.svg', 'More', 4),
//                   ],
//                 ),
//               ),

//               // Floating center '+' button
//               Positioned(
//                 top: -25,
//                 left: MediaQuery.of(context).size.width / 2 - 25,
//                 child: GestureDetector(
//                   onTap: () => controller.changeTab(2),
//                   child: Container(
//                     height: 80,
//                     width: 80,
//                     decoration: const BoxDecoration(
//                       color: Color(0xFF21B67C),
//                       shape: BoxShape.circle,
//                       boxShadow: [
//                         BoxShadow(
//                             color: Colors.black26,
//                             blurRadius: 10,
//                             offset: Offset(0, 4))
//                       ],
//                     ),
//                     child: Center(
//                       child: SvgPicture.asset(
//                         'assets/icons/Plus.svg', // Ensure correct name and path
//                         height: 48,
//                         width: 48,
//                         color: Colors.white,
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ));
//   }

//   Widget _buildNavItem(String icon, String label, int index) {
//     final isSelected = controller.selectedIndex.value == index;
//     return GestureDetector(
//       onTap: () => controller.changeTab(index),
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           SvgPicture.asset(
//             'assets/icons/$icon',
//             height: 24,
//             colorFilter: const ColorFilter.mode(
//               TColors.primary,
//               BlendMode.srcIn,
//             ),
//           ),
//           const SizedBox(height: 4),
//           Text(
//             label,
//             style: TextStyle(
//               fontSize: 12,
//               color: isSelected ? const Color(0xFF21B67C) : Colors.black87,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:muslim_calendar/utils/constants/colors.dart';

import '../../controllers/commonControllers/navController.dart';

class CustomBottomNavBar extends StatelessWidget {
  final NavController controller = Get.put(NavController());

  CustomBottomNavBar({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 90,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Bottom navigation bar
          Container(
            height: 90,
            decoration: const BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(blurRadius: 4, color: Colors.black12)],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem('solar-calendar.svg', 'Calendar', 0),
                _buildNavItem('prayer-times.svg', 'Prayers', 1),
                const SizedBox(width: 60), // space for floating button
                _buildNavItem('kaaba.svg', 'Qibla', 3),
                _buildNavItem('clipboard-more.svg', 'More', 4),
              ],
            ),
          ),

          // Floating center '+' button
          Positioned(
            top: -25,
            left: MediaQuery.of(context).size.width / 2 - 25,
            child: InkWell(
              borderRadius: BorderRadius.circular(40),
              onTap: () => controller.changeTab(2),
              child: Container(
                height: 80,
                width: 80,
                decoration: const BoxDecoration(
                  color: Color(0xFF21B67C),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    )
                  ],
                ),
                child: Center(
                  child: SvgPicture.asset(
                    'assets/icons/Plus.svg',
                    height: 48,
                    width: 48,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(String icon, String label, int index) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => controller.changeTab(index),
      child: Obx(() {
        final isSelected = controller.selectedIndex.value == index;
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              'assets/icons/$icon',
              height: 24,
              colorFilter: ColorFilter.mode(
                isSelected ? const Color(0xFF21B67C) : TColors.primary,
                BlendMode.srcIn,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? const Color(0xFF21B67C) : Colors.black87,
              ),
            ),
          ],
        );
      }),
    );
  }
}
