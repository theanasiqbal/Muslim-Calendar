import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/onBoardingControllers/islamic_school_controller.dart';
import '../../utils/constants/colors.dart';

class IslamicSchoolSelector extends StatelessWidget {
  IslamicSchoolSelector({super.key});

  final IslamicSchoolController controller = Get.put(IslamicSchoolController());

  Widget _buildSchoolOption(BuildContext context, int index, String school) {
    return Obx(() {
      final isSelected = controller.selectedSchoolIndex.value == index;
      return GestureDetector(
        onTap: () => controller.selectSchool(school, index),
        child: Container(
          key: Key('school_option_${index == 0 ? 'sunni' : 'shia'}'),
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
                    style: Theme.of(context).textTheme.titleMedium!.copyWith(color: TColors.white)
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget build(BuildContext context) {
    return Row(
      children: [
        _buildSchoolOption(context, 0, 'Sunni'),
        _buildSchoolOption(context, 1, 'Shia'),
      ],
    );
  }
}
