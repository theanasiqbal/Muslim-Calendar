import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:muslim_calendar/common/widgets/custom_app_bar.dart';
import 'package:muslim_calendar/controllers/commonControllers/navController.dart';
import 'package:muslim_calendar/utils/constants/colors.dart';
import 'package:muslim_calendar/utils/device/device_utility.dart';
import 'package:muslim_calendar/common/widgets/TIconSvg.dart';
import '../../../routes/app_routes.dart';
import 'qiblaCompass.dart';
import '../../../controllers/features/qiblaController.dart';
import 'package:muslim_calendar/common/widgets/backHandler.dart';
import 'qibla_finder_widget.dart';

class QiblaScreen extends StatefulWidget {
  const QiblaScreen({super.key});

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen> {
  late QiblaController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(QiblaController());
  }

  @override
  void dispose() {
    Get.delete<QiblaController>();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BackHandler(
      child: SafeArea(
        bottom: true,
        child: Scaffold(
          backgroundColor: TColors.white,
          appBar: CustomAppBar(
            title: "",
            showLeading: true,
            showOtherIcons: false,
            showViewTypeIcon: false,
            showSearch: false,
            bgColor: Colors.white,
            onLeadingTap: () {
              final navController = Get.find<NavController>();
              navController.resetIndex();
            },
          ),
          body: Obx(() {
            if (controller.loading.value) {
              return const Center(child: CircularProgressIndicator());
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Title
                Text(
                  'qibla'.tr,
                  style: Theme.of(context).textTheme.titleLarge!.copyWith(
                        color: TColors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                ),

                const SizedBox(height: 30),

                // Location container
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    width: TDeviceUtils.getScreenWidth(context) * 0.85,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: TColors.primary, width: 1.5),
                      color: TColors.primary.withOpacity(0.1),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.location_on,
                            color: TColors.primary, size: 20),
                        const SizedBox(width: 6),
                        Obx(() {
                          if (controller.city.value.isEmpty) {
                            return Text(
                              "fetchLocation".tr,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium!
                                  .copyWith(
                                    color: TColors.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                            );
                          }
                          return Text(
                            controller.city.value,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium!
                                .copyWith(
                                  color: TColors.primary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),

                // Always reserve space, but fade the text in/out smoothly
                AnimatedOpacity(
                  opacity: controller.isAligned.value ? 1 : 0,
                  duration: const Duration(milliseconds: 300),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      "mayYourSalahBeAccepted".tr,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),

                // Compass section slightly above center
                const SizedBox(height: 40),
                Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    // Compass
                    QiblaCompass(
                      qiblaDirection: controller.qiblaDirection.value,
                      currentHeading: controller.currentHeading.value,
                      isAligned: controller.isAligned.value,
                    ),

                    const SizedBox(height: 35),

                    // Instruction text (just below compass)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 40.0),
                      child: Text(
                        textAlign: TextAlign.center,
                        controller.isAligned.value
                            ? "qiblaLockedInstruction".tr
                            : "qiblaNotLockedInstruction".tr,
                        style: TextStyle(
                          color: controller.isAligned.value
                              ? TColors.primary
                              : Colors.grey.shade600,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                // Hiding ad placeholder
                // Container(
                //   margin: const EdgeInsets.symmetric(horizontal: 20),
                //   height: 50,
                //   decoration: BoxDecoration(
                //     color: Colors.grey.shade200,
                //     borderRadius: BorderRadius.circular(8),
                //     border: Border.all(color: Colors.grey.shade300),
                //   ),
                //   alignment: Alignment.center,
                //   child: const Text("your ad here"),
                // ),

                const SizedBox(height: 25),
              ],
            );
          }),
        ),
      ),
    );
  }
}
