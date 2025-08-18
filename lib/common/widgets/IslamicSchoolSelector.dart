import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/onBoardingControllers/islamic_school_controller.dart';

class IslamicSchoolSelector extends StatelessWidget {
  IslamicSchoolSelector({super.key});

  final IslamicSchoolController controller = Get.put(IslamicSchoolController());

  Widget _buildSchoolOption(String school) {
    return Obx(() {
      final isSelected = controller.selectedSchool.value == school;
      return GestureDetector(
        onTap: () => controller.selectSchool(school),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                  color: Colors.transparent,
                ),
                child: isSelected
                    ? Center(
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                    ),
                  ),
                )
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  school,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _buildSchoolOption('Sunni'),
        _buildSchoolOption('Shia'),
      ],
    );
  }
}
