import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:muslim_calendar/common/widgets/TIconSvg.dart';
import 'package:muslim_calendar/common/widgets/custom_app_bar.dart';
import 'package:muslim_calendar/routes/app_routes.dart';
import 'package:muslim_calendar/utils/constants/colors.dart';
import 'package:muslim_calendar/utils/device/device_utility.dart';
import '../../../controllers/features/prayerController.dart';
import '../../../utils/constants/sizes.dart';

class PrayerScreen extends StatelessWidget {
  const PrayerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final PrayerController controller = Get.put(PrayerController());

    return Scaffold(
      appBar: const CustomAppBar(
        title: "",
        showLeading: false,
        showOtherIcons: false,
        spacing: 3,
      ),
      body: SafeArea(
        child: Obx(() {
          // 🔹 Show loader while fetching data
          if (controller.isLoading.value) {
            return const Center(
              child: CircularProgressIndicator(color: TColors.primary),
            );
          }

          // 🔹 Show actual content once loaded
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    const Expanded(child: SizedBox.shrink()),
                    const Text('Prayer Times'),
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: InkWell(
                          onTap: (){
                            Get.toNamed(AppRoutes.prayerSettings);
                          },
                          child: TIconSvg.buildSvgPicture(
                            src: 'assets/icons/rivet-icons_settings.svg',
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: TSizes.spaceBtwInputFields),

                // Next Prayer Container
                Obx(() => Container(
                      width: double.infinity,
                      height: TDeviceUtils.getScreenHeight() * 0.2,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: TColors.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            controller.remainingTime.value,
                            style: const TextStyle(
                              color: TColors.white,
                              fontSize: 16,
                            ),
                          ),
                          TextButton.icon(
                            icon: const Icon(
                              Icons.location_on,
                              color: TColors.white,
                            ),
                            onPressed: () {},
                            label: Text(
                              controller.locationName.value,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall!
                                  .copyWith(color: TColors.white),
                            ),
                          )
                        ],
                      ),
                    )),

                const SizedBox(height: TSizes.spaceBtwInputFields),

                // Hijri + Gregorian Date (static for now)
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      '4 Dhu al-Hijjah, 1446 AH',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '2 June, 2025',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),

                // Prayer times list
                Expanded(
                  child: Obx(() => ListView.builder(
                        itemCount: controller.prayerTimes.length,
                        itemBuilder: (context, index) {
                          final prayer = controller.prayerTimes[index];
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    TIconSvg.buildSvgPicture(
                                      src: prayer['icon']!,
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Text(
                                        prayer['name']!,
                                        style: const TextStyle(
                                          color: TColors.darkGrey,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      prayer['time']!,
                                      style: const TextStyle(
                                        color: TColors.darkGrey,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                const Divider(
                                  height: 1,
                                  color: TColors.grey,
                                )
                              ],
                            ),
                          );
                        },
                      )),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
