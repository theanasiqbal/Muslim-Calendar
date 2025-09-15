import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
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
      appBar: CustomAppBar(
        title: "",
        showLeading: false,
        showOtherIcons: false,
        // spacing: 3,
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
                          onTap: () {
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
                            onPressed: () {
                              //controller.initPrayerData();
                            },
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

                // Hijri + Gregorian Date (centered with arrows near screen edges)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 0.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left,
                            color: TColors.primary, size: 28),
                        onPressed: () => controller.changeDate(-1),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Obx(() => Text(
                                  controller.hijriDate.value,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.black,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                )),
                            const SizedBox(height: 4),
                            Text(
                              DateFormat('d MMMM,yyyy').format(DateTime.now()),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 14,
                              ),
                            )
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.chevron_right,
                            color: TColors.primary, size: 28),
                        onPressed: () => controller.changeDate(1),
                      ),
                    ],
                  ),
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
                                  crossAxisAlignment: CrossAxisAlignment
                                      .center, // ✅ aligns everything by center
                                  children: [
                                    TIconSvg.buildSvgPicture(
                                      src: prayer['icon']!,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        prayer['name']!,
                                        style: const TextStyle(
                                          color: TColors.darkGrey,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                    Column(
                                      mainAxisSize: MainAxisSize
                                          .min, // ✅ keeps column as small as possible
                                      crossAxisAlignment: CrossAxisAlignment
                                          .end, // align right edge
                                      children: [
                                        if (prayer['adjusted'] == true) ...[
                                          SvgPicture.asset(
                                            'assets/icons/adjustedprayericon.svg',
                                            height: 15,
                                            width: 15,
                                          ),
                                          const SizedBox(height: 4),
                                        ],
                                        Text(
                                          prayer['time']!,
                                          style: const TextStyle(
                                            color: TColors.darkGrey,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 11),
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
