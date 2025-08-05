import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:muslim_calendar/common/widgets/custom_app_bar.dart';
import 'package:muslim_calendar/utils/constants/colors.dart';
import 'package:muslim_calendar/utils/device/device_utility.dart';

import '../../../common/widgets/TIconSvg.dart';
import 'qiblaCompass.dart';
import '../../../controllers/features/qiblaController.dart';

class QiblaScreen extends StatelessWidget {
  const QiblaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final QiblaController controller = Get.put(QiblaController());

    return SafeArea(
      child: Scaffold(
        appBar: const CustomAppBar(title: '1446'),
        body: Obx(() {
          if (controller.loading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                width: TDeviceUtils.getScreenWidth(context) * 0.77,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: TColors.primary, width: 1.5),
                  color: TColors.primary.withOpacity(0.15),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.location_on, color: TColors.primary, size: 16.h),
                    const SizedBox(width: 8),
                    Obx(() {
                      if (controller.city.value.isEmpty) {
                        return const Text("Fetching location...");
                      }

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          controller.isAligned.value ? const SizedBox.shrink() :Text(
                            "${controller.position.latitude.toStringAsFixed(6)}, ${controller.position.longitude.toStringAsFixed(6)},",
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall!
                                .copyWith(color: TColors.primary),
                          ),
                          Text(
                            controller.city.value,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall!
                                .copyWith(color: TColors.primary),
                          ),
                        ],
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                controller.isAligned.value ? "May your Salah be accepted!" : "",
                style: TextStyle(
                  color:
                      controller.isAligned.value ? Colors.green : Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 20),
              TIconSvg.buildSvgPicture(src: 'assets/icons/kaaba_compass.svg', height: 40),
              QiblaCompass(
                qiblaDirection: controller.qiblaDirection.value,
                currentHeading: controller.currentHeading.value,
                isAligned: controller.isAligned.value,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 30.0),
                child: Text(
                  textAlign: TextAlign.center,
                  controller.isAligned.value
                      ? "Qibla direction locked.\nyou can begin your prayer now."
                      : "Align your device, direction not locked yet.",
                  style: TextStyle(
                    color:
                        controller.isAligned.value ? Colors.green : Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              // Obx(() => Text(
              //   "Qibla: ${controller.qiblaDirection.value.toStringAsFixed(2)}°",
              //   style: const TextStyle(fontSize: 14),
              // )),
              // Obx(() => Text(
              //   "Device Heading: ${controller.currentHeading.value.toStringAsFixed(2)}°",
              //   style: const TextStyle(fontSize: 14),
              // )),
              // Obx(() => Text(
              //   "Angle Difference: ${controller.angleDifference.value.toStringAsFixed(2)}°",
              //   style: const TextStyle(fontSize: 14),
              // )),
            ],
          );
        }),
      ),
    );
  }
}
