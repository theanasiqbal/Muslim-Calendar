import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:muslim_calendar/common/widgets/TIconSvg.dart';
import 'package:muslim_calendar/common/widgets/custom_app_bar.dart';
import 'package:muslim_calendar/routes/app_routes.dart';
import 'package:muslim_calendar/utils/constants/colors.dart';
import '../../../controllers/features/prayerController.dart';
import '../../../utils/constants/sizes.dart';
import '../../../utils/helpers/user_preference.dart';

class PrayerScreen extends StatelessWidget {
  const PrayerScreen({super.key});

  // Helper method to get responsive font size
  double _getResponsiveFontSize(BuildContext context, double baseSize) {
    // Pixel 6a width: 412.0 logical pixels (use this as baseline)
    const double baseWidth = 412.0;
    final double screenWidth = MediaQuery.of(context).size.width;
    final double scaleFactor = screenWidth / baseWidth;

    // Clamp scale factor between 0.85 and 1.15 to avoid extreme sizes
    final double clampedScale = scaleFactor.clamp(0.85, 1.15);
    return baseSize * clampedScale;
  }

  @override
  Widget build(BuildContext context) {
    final PrayerController controller = Get.put(PrayerController());

    final List<Map<String, dynamic>> conventions = [
      {"id": 0, "name": "Jafari / Shia Ithna-Ashari"},
      {"id": 1, "name": "University of Islamic Sciences, Karachi"},
      {"id": 2, "name": "Islamic Society of North America"},
      {"id": 3, "name": "Muslim World League"},
      {"id": 4, "name": "Umm Al-Qura University, Makkah"},
      {"id": 5, "name": "Egyptian General Authority of Survey"},
      {"id": 7, "name": "Institute of Geophysics, University of Tehran"},
      {"id": 8, "name": "Gulf Region"},
      {"id": 9, "name": "Kuwait"},
      {"id": 10, "name": "Qatar"},
      {"id": 11, "name": "Majlis Ugama Islam Singapura, Singapore"},
      {"id": 12, "name": "Union Organization islamic de France"},
      {"id": 13, "name": "Diyanet İşleri Başkanlığı, Turkey"},
      {"id": 14, "name": "Spiritual Administration of Muslims of Russia"},
      {"id": 15, "name": "Moonsighting Committee Worldwide"},
      {"id": 16, "name": "Dubai (experimental)"},
      {"id": 17, "name": "Jabatan Kemajuan Islam Malaysia (JAKIM)"},
      {"id": 18, "name": "Tunisia"},
      {"id": 19, "name": "Algeria"},
      {"id": 20, "name": "KEMENAG - Indonesia"},
      {"id": 21, "name": "Morocco"},
      {"id": 22, "name": "Comunidade Islamica de Lisboa"},
      {"id": 23, "name": "Ministry of Awqaf - Jordan"},
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CustomAppBar(
        title: "",
        showLeading: true,
        showOtherIcons: false,
        showViewTypeIcon: false,
        showSearch: false,
        bgColor: Colors.white,
        onLeadingTap: () => Get.back(),
      ),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const Center(
              child: CircularProgressIndicator(color: TColors.primary),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        const Expanded(child: SizedBox.shrink()),
                        Text(
                          "prayerTimes".tr,
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: _getResponsiveFontSize(context, 16),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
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
                  ],
                ),
              ),

              // Next Prayer Container
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Obx(() => Container(
                      width: double.infinity,
                      height: 150,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF4CAF93), Color(0xFF45A085)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: Opacity(
                              opacity: 0.60,
                              child: Align(
                                alignment: Alignment.bottomRight,
                                child: SizedBox(
                                  width: 200,
                                  child: Image.asset(
                                    'assets/icons/prayerIcons/mosque_png.png',
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (context, error, stackTrace) =>
                                            const SizedBox(),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Text(
                                  controller.remainingTime.value,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize:
                                        _getResponsiveFontSize(context, 18),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.location_on,
                                      color: Colors.white,
                                      size: _getResponsiveFontSize(context, 20),
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        controller.locationName.value,
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: _getResponsiveFontSize(
                                              context, 16),
                                          fontWeight: FontWeight.w500,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Builder(
                                  builder: (context) {
                                    final storedId =
                                        UserPreferencesUtils.conventionId;
                                    final id =
                                        storedId != null && storedId.isNotEmpty
                                            ? int.parse(storedId)
                                            : 1;
                                    final selectedConvention =
                                        conventions.firstWhere(
                                      (c) => c["id"] == id,
                                    );

                                    return Text(
                                      '${selectedConvention["name"]}',
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(0.8),
                                        fontSize:
                                            _getResponsiveFontSize(context, 12),
                                      ),
                                      textAlign: TextAlign.center,
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )),
              ),

              const SizedBox(height: 20),

              // Date Navigation
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: Icon(
                        Icons.chevron_left,
                        color: TColors.primary,
                        size: _getResponsiveFontSize(context, 32),
                      ),
                      onPressed: () => controller.changeDate(-1),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Obx(() => Text(
                                controller.hijriDate.value,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: _getResponsiveFontSize(context, 16),
                                  fontWeight: FontWeight.w600,
                                ),
                              )),
                          const SizedBox(height: 4),
                          Text(
                            DateFormat('d MMMM, yyyy').format(DateTime.now()),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: _getResponsiveFontSize(context, 14),
                            ),
                          )
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.chevron_right,
                        color: TColors.primary,
                        size: _getResponsiveFontSize(context, 32),
                      ),
                      onPressed: () => controller.changeDate(1),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Prayer times list
              Expanded(
                child: Obx(() => ListView.builder(
                      padding: EdgeInsets.zero,
                      itemCount: controller.prayerTimes.length,
                      itemBuilder: (context, index) {
                        final prayer = controller.prayerTimes[index];

                        if (!prayer.containsKey('alarmEnabled')) {
                          prayer['alarmEnabled'] = true.obs;
                        }

                        return Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 12, horizontal: 20),
                              child: Row(
                                children: [
                                  TIconSvg.buildSvgPicture(
                                    src: prayer['icon']!,
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Text(
                                      prayer['name']!,
                                      style: TextStyle(
                                        color: Colors.grey[800],
                                        fontSize:
                                            _getResponsiveFontSize(context, 15),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  if (prayer['adjusted'] == true) ...[
                                    SvgPicture.asset(
                                      'assets/icons/adjustedprayericon.svg',
                                      height:
                                          _getResponsiveFontSize(context, 16),
                                      width:
                                          _getResponsiveFontSize(context, 16),
                                    ),
                                    const SizedBox(width: 12),
                                  ],
                                  Obx(() {
                                    final alarmEnabled =
                                        prayer['alarmEnabled'] as RxBool;
                                    return InkWell(
                                      onTap: () async {
                                        final newValue = !alarmEnabled.value;
                                        alarmEnabled.value = newValue;
                                        await controller.togglePrayerAlarm(
                                          prayer['name']!,
                                          newValue,
                                        );
                                      },
                                      child: SvgPicture.asset(
                                        alarmEnabled.value
                                            ? 'assets/icons/alarm_alert.svg'
                                            : 'assets/icons/alarm_silent.svg',
                                        height:
                                            _getResponsiveFontSize(context, 20),
                                        width:
                                            _getResponsiveFontSize(context, 20),
                                      ),
                                    );
                                  }),
                                  const SizedBox(width: 12),
                                  SizedBox(
                                    width: 70,
                                    child: Text(
                                      prayer['time']!,
                                      style: TextStyle(
                                        color: Colors.grey[800],
                                        fontSize:
                                            _getResponsiveFontSize(context, 15),
                                        fontWeight: FontWeight.w500,
                                      ),
                                      textAlign: TextAlign.right,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // FULL WIDTH DIVIDER
                            Container(
                              height: 1,
                              color: Colors.grey[300],
                              width: double.infinity,
                            ),
                          ],
                        );
                      },
                    )),
              ),
            ],
          );
        }),
      ),
    );
  }
}
