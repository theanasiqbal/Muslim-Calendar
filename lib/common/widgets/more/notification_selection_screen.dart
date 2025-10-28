import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:muslim_calendar/common/widgets/custom_app_bar.dart';
import 'package:muslim_calendar/controllers/onBoardingControllers/language_controller.dart';
import 'package:muslim_calendar/services/hijri_local_notification_service.dart';
import 'package:muslim_calendar/utils/constants/colors.dart';
import 'package:muslim_calendar/utils/helpers/user_preference.dart';
import '../../../controllers/features/more/moreController.dart';
import '../../../utils/constants/image_strings.dart';
import '../TIconSvg.dart';
import '../customSnackbar.dart';

class NotificationSettingsScreen extends StatelessWidget {
  // Use Get.find() instead of Get.put() if controller is already initialized elsewhere
  // Or keep Get.put() but add permanent: true if needed
  final MoreController moreController = Get.put(MoreController());

  NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: '',
        showLeading: true,
        showOtherIcons: false,
      ),
      body: Column(
        children: [
          // --- Centered Title ---
          Padding(
            padding: const EdgeInsets.fromLTRB(0.0, 2.0, 0.0, 18.0),
            child: Center(
              child: Text(
                'notificationSettings'.tr,
                style: Theme.of(context).textTheme.titleLarge!.copyWith(
                      color: TColors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              spacing: 20,
              children: [
                TIconSvg.buildSvgPicture(src: TImages.notification),
                Text(
                  'dailyHijri'.tr,
                  style: Theme.of(context)
                      .textTheme
                      .labelLarge!
                      .copyWith(fontSize: 14),
                ),
                const Spacer(),
                // Only ONE Obx wrapping the switch
                Obx(
                  () => Transform.scale(
                    scale: 0.7,
                    alignment: Alignment.centerRight,
                    child: CupertinoSwitch(
                      value: moreController.notificationsEnabled.value,
                      onChanged: (newValue) async {
                        moreController.notificationsEnabled.value = newValue;
                        if (newValue == true) {
                          await HijriNotificationService
                              .scheduleDailyNotification();
                        } else {
                          await HijriNotificationService
                              .cancelAllNotifications();
                        }
                      },
                      activeTrackColor: TColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
