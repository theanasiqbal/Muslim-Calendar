import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:muslim_calendar/common/widgets/CustomToggleButton.dart';
import 'package:muslim_calendar/common/widgets/TIconSvg.dart';
import 'package:muslim_calendar/common/widgets/custom_app_bar.dart';
import 'package:muslim_calendar/controllers/features/prayerController.dart';
import 'package:muslim_calendar/views/features/Prayer/AsrCalculationScreen.dart';
import 'package:muslim_calendar/views/features/Prayer/PrayerCorrectionScreen.dart';

import '../../../utils/constants/colors.dart';
import '../../../utils/helpers/user_preference.dart';

// Import the new controller

class SettingsController extends GetxController {
  var autoDetectLocation = true.obs;
  var selectedConventionId = 1.obs;
  var selectedConventionName = "University of Islamic Sciences, Karachi".obs;
  var location = "Unknown".obs;

  var asrMethod = 0.obs;

  // @override
  // void onInit() {
  //   super.onInit();
  //   _loadAsrMethod();
  //   _loadLocation();
  //   _loadConvention(); // ✅ load convention from prefs
  // }
  @override
  void onInit() {
    super.onInit();

    // Defer reactive updates until after first frame
    Future.delayed(Duration.zero, () {
      _loadAsrMethod();
      _loadLocation();
      _loadConvention();
    });
  }

  Future<void> _loadAsrMethod() async {
    final stored = UserPreferencesUtils.schoolOfPractise;
    if (stored != null && stored.isNotEmpty) {
      asrMethod.value = int.parse(stored);
    }
  }

  void updateAsrMethod(int value) {
    asrMethod.value = value;
    UserPreferencesUtils.storePractice(value.toString());
  }

  Future<void> _loadLocation() async {
    // final prayerController = Get.find<PrayerController>();
    // prayerController.initPrayerData();
    if (UserPreferencesUtils.hasStoredLocation) {
      final city = UserPreferencesUtils.city;
      location.value = city ?? "Unknown";
    } else {
      location.value = "Location not set";
    }
  }

  // ✅ NEW: Load saved convention
  Future<void> _loadConvention() async {
    final storedId = UserPreferencesUtils.conventionId;
    print('conventionId $storedId');
    if (storedId != null && storedId.isNotEmpty) {
      final id = int.parse(storedId);
      final selected = conventions.firstWhere(
        (c) => c["id"] == id,
        orElse: () => conventions[1], // default Karachi
      );
      selectedConventionId.value = selected["id"];
      selectedConventionName.value = selected["name"];
    }
  }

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

  void selectConvention(int id) {
    final selected = conventions.firstWhere((c) => c["id"] == id);
    selectedConventionId.value = selected["id"];
    selectedConventionName.value = selected["name"];

    UserPreferencesUtils.storeConventionId(id.toString());

    final prayerController = Get.find<PrayerController>();
    final lat = UserPreferencesUtils.latitude;
    final lng = UserPreferencesUtils.longitude;
    if (lat != null && lng != null) {
      prayerController.fetchPrayerTimes(lat, lng);
    }
  }
}

class PrayerSettingScreen extends StatelessWidget {
  final SettingsController controller = Get.put(SettingsController());
  final PrayerTimeController prayerTimeController =
      Get.put(PrayerTimeController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: "",
        showLeading: true,
        showOtherIcons: false,
      ),
      body: Obx(() => ListView(
            children: [
              ListTile(
                leading: TIconSvg.buildSvgPicture(
                    src: 'assets/icons/map_marker.svg', height: 24, width: 24),
                title: Text("location".tr),
                subtitle: Obx(() => Text(controller.location.value)),
                onTap: () async {
                  // Show Material loader dialog
                  Get.dialog(
                    const Center(
                      child: CircularProgressIndicator(color: TColors.primary),
                    ),
                    barrierDismissible: false,
                  );

                  // 👇 Only here fetch new location + update prayers
                  final prayerController = Get.find<PrayerController>();
                  await prayerController.initPrayerData();

                  // Fetch new location
                  await controller._loadLocation();

                  // Close loader
                  Get.back();
                },
              ),

              ListTile(
                leading: TIconSvg.buildSvgPicture(
                    src: 'assets/icons/prayerTimeConventions.svg'),
                title: Text("prayerTimeConventions".tr),
                subtitle: Text(controller.selectedConventionName.value),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () async {
                  final selectedId =
                      await Get.to(() => ConventionSelectionScreen());
                  if (selectedId != null) {
                    controller.selectConvention(selectedId);
                  }
                },
              ),
              ListTile(
                leading: TIconSvg.buildSvgPicture(
                    src: 'assets/icons/asr_calculation.svg',
                    height: 24,
                    width: 24),
                title: Text("asrCalculationJuristicMethod".tr),
                subtitle: Obx(() => Text(
                      controller.asrMethod.value == 0
                          ? "standardShafiMalikiHanbali".tr
                          : "hanafi".tr,
                    )),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () async {
                  await Get.to(() => AsrCalculationScreen());
                  controller._loadAsrMethod(); // refresh value after returning
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.access_time,
                  color: TColors.lightDarkGrey,
                  size: 24,
                ),
                title: Text("prayerManualCorrections".tr),
                subtitle: Obx(() => Text(
                      "[ ${prayerTimeController.getFormattedAdjustments()} ]",
                      style: const TextStyle(
                        color:
                            // prayerTimeController.prayerTimeAdjustments
                            //         .any((adj) => adj != 0)
                            //     ? TColors.primary
                            //     :
                            Colors.grey,
                      ),
                    )),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () async {
                  await Get.to(() => PrayerTimeCorrectionsScreen());
                  // Refresh the adjustments when returning from the corrections screen
                  prayerTimeController.loadAdjustments();
                },
              ),
              // Padding(
              //   padding: const EdgeInsets.only(left: 20.0, right: 24),
              //   child: Row(
              //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
              //     children: [
              //       Row(
              //         children: [
              //           TIconSvg.buildSvgPicture(
              //             src: 'assets/icons/map_marker.svg',
              //             height: 24,
              //             width: 24,
              //           ),
              //           const SizedBox(width: 8),
              //           Text(
              //             "Auto Detect Location",
              //             style: Theme.of(context)
              //                 .textTheme
              //                 .labelLarge!
              //                 .copyWith(fontSize: 14),
              //           ),
              //         ],
              //       ),
              //       Obx(() => CustomToggleButton(
              //             value: controller.autoDetectLocation.value,
              //             onChanged: (newValue) {
              //               controller.autoDetectLocation.value = newValue;
              //               // If needed, persist this in preferences:
              //               // UserPreferencesUtils.storeAutoDetectLocation(newValue);
              //             },
              //           )),
              //     ],
              //   ),
              // ),
            ],
          )),
    );
  }
}

class ConventionSelectionScreen extends StatelessWidget {
  final SettingsController controller = Get.find<SettingsController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: CustomAppBar(
          title: "",
          showLeading: true,
          showOtherIcons: false,
        ),
        body: SafeArea(
          child: ListView.builder(
            itemCount: controller.conventions.length,
            itemBuilder: (context, index) {
              final convention = controller.conventions[index];
              return Obx(() => RadioListTile<int>(
                    value: convention["id"],
                    groupValue: controller.selectedConventionId.value,
                    activeColor: TColors.primary,
                    title: Text(convention["name"]),
                    onChanged: (val) {
                      if (val != null) {
                        controller.selectConvention(val);
                        Get.back(result: val);
                      }
                    },
                  ));
            },
          ),
        ));
  }
}
