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
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final screenWidth = MediaQuery.of(context).size.width;

    return SizedBox(
      height: 70 + bottomPadding,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Bottom navigation bar
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: EdgeInsets.only(bottom: bottomPadding),
              height: 70 + bottomPadding,
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [BoxShadow(blurRadius: 4, color: Colors.black12)],
              ),
              child: Row(
                children: [
                  // Left side icons
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildNavItem('solar-calendar.svg', "calendarTitle", 0),
                        _buildNavItem('prayer-times.svg', "prayers", 1),
                      ],
                    ),
                  ),
                  // Center space for floating button
                  const SizedBox(width: 80),
                  // Right side icons
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildNavItem('kaaba.svg', "qibla", 3),
                        _buildNavItem('clipboard-more.svg', "more", 4),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Floating center '+' button
          Positioned(
            top: -25,
            left: screenWidth / 2 - 40,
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
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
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
                label.tr,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? const Color(0xFF21B67C) : Colors.black87,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
