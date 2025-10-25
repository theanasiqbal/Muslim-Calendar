import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:muslim_calendar/routes/app_routes.dart';
import 'package:muslim_calendar/utils/helpers/user_preference.dart';
import '../../../common/widgets/CustomGraidentLine.dart';
import '../../../common/widgets/CustomToggleButton.dart';
import '../../../common/widgets/custom_app_bar.dart';
import '../../../controllers/features/calendar_settings_controller.dart';
import '../../../utils/constants/colors.dart';

class CalendarSettingsScreen extends StatefulWidget {
  const CalendarSettingsScreen({super.key});

  @override
  State<CalendarSettingsScreen> createState() => _CalendarSettingsScreenState();
}

class _CalendarSettingsScreenState extends State<CalendarSettingsScreen> {
  bool isMuslimHolidaysEnabled = true;
  bool isAwarenessEnabled = true;
  bool isCommunityEnabled = true;
  bool isUrsEnabled = true;

  final CalendarSettingsController controller =
      Get.put(CalendarSettingsController());

  String? userName;
  String? userEmail;

  @override
  void initState() {
    super.initState();
    _loadUserPrefs();
  }

  void _loadUserPrefs() {
    setState(() {
      userName = UserPreferencesUtils.getName.isNotEmpty &&
              UserPreferencesUtils.getName != "null"
          ? UserPreferencesUtils.getName
          : null;

      userEmail = UserPreferencesUtils.getEmail.isNotEmpty &&
              UserPreferencesUtils.getEmail != "null"
          ? UserPreferencesUtils.getEmail
          : null;
    });
  }

  Widget _buildSectionHeader(String title) {
    return Container(
      width: double.infinity,
      height: 45,
      color: TColors.buttonPrimary,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Text(
        title,
        style: const TextStyle(
            fontFamily: 'Pontano Sans',
            fontWeight: FontWeight.w700,
            fontSize: 14,
            color: Colors.black,
            height: 0,
            letterSpacing: -0.3),
      ),
    );
  }

  Widget _buildSettingRow({
    required String iconPath,
    required String label,
    required Widget trailing,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 23, // fixed width box for icons
            height: 25, // ensures alignment
            child: Center(
              child: SvgPicture.asset(
                iconPath,
                fit: BoxFit.contain,
              ),
            ),
          ),
          const SizedBox(width: 12), // consistent spacing
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: 'Pontano Sans',
                fontWeight: FontWeight.w500,
                fontSize: 14,
                height: 1.2,
                letterSpacing: -0.02,
                color: Colors.black,
              ),
            ),
          ),
          trailing,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: '',
        showLeading: true,
        showSearch: false,
        showOtherIcons: false,
        onLeadingTap: () => Get.back(),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Calendar Title
          Center(
            child: Text(
              "calendarTitle".tr,
              style: TextStyle(
                fontFamily: 'Pontano Sans',
                fontWeight: FontWeight.w500,
                fontSize: 14,
                height: 2,
                color: Colors.black,
              ),
            ),
          ),
          const SizedBox(height: 10),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: userName != null && userEmail != null
                ? RichText(
                    text: TextSpan(
                      children: [
                        WidgetSpan(
                          alignment: PlaceholderAlignment.baseline,
                          baseline: TextBaseline.alphabetic,
                          child: Transform.translate(
                            offset: const Offset(0, -6),
                            child: Text(
                              userName!,
                              style: const TextStyle(
                                fontFamily: 'Pontano Sans',
                                fontWeight: FontWeight.w700,
                                fontSize: 20,
                                color: TColors.primary,
                              ),
                            ),
                          ),
                        ),
                        TextSpan(
                          text: ' ($userEmail)',
                          style: const TextStyle(
                            fontFamily: 'Pontano Sans',
                            fontWeight: FontWeight.w400,
                            fontSize: 20,
                            color: Color.fromRGBO(157, 157, 157, 1),
                          ),
                        ),
                      ],
                    ),
                  )
                : RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: "signInPrompt".tr,
                          style: const TextStyle(
                            fontFamily: 'Pontano Sans',
                            fontWeight: FontWeight.w700,
                            fontSize: 20,
                            color: TColors.primary,
                          ),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () {
                              Get.toNamed(AppRoutes.loginScreen);
                            },
                        ),
                        TextSpan(
                          text: "syncCalendarSettingsHint".tr,
                          style: TextStyle(
                            fontFamily: 'Pontano Sans',
                            fontWeight: FontWeight.w400,
                            fontSize: 14,
                            color: Color.fromRGBO(157, 157, 157, 1),
                          ),
                        ),
                      ],
                    ),
                  ),
          ),

          const SizedBox(height: 8),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 15.0),
            child: CustomGradientLine(),
          ),
          const SizedBox(height: 15),

          /// Calendar Preferences Section
          _buildSectionHeader("calendarPreferences".tr),
          // _buildSettingRow(
          //   iconPath: "assets/icons/muslimHolidays.svg",
          //   label: "Muslim Holidays",
          //   trailing: CustomToggleButton(
          //     value: isMuslimHolidaysEnabled,
          //     onChanged: (val) => setState(() => isMuslimHolidaysEnabled = val),
          //   ),
          // ),
          // _buildSettingRow(
          //   iconPath: "assets/icons/awareness.svg",
          //   label: "Awareness & Spiritual",
          //   trailing: CustomToggleButton(
          //     value: isAwarenessEnabled,
          //     onChanged: (val) => setState(() => isAwarenessEnabled = val),
          //   ),
          // ),
          // _buildSettingRow(
          //   iconPath: "assets/icons/community-meeting.svg",
          //   label: "Community & Cultural Observance",
          //   trailing: CustomToggleButton(
          //     value: isCommunityEnabled,
          //     onChanged: (val) => setState(() => isCommunityEnabled = val),
          //   ),
          // ),
          // _buildSettingRow(
          //   iconPath: "assets/icons/saint-basil-cathedral.svg",
          //   label: "Urs / Local Saints’ Commemorations",
          //   trailing: CustomToggleButton(
          //     value: isUrsEnabled,
          //     onChanged: (val) => setState(() => isUrsEnabled = val),
          //   ),
          // ),

          _buildSettingRow(
            iconPath: "assets/icons/muslimHolidays.svg",
            label: "muslimHolidays".tr,
            trailing: CustomToggleButton(
              value: true, // always ON
              onChanged: (_) {}, // disabled
            ),
          ),
          _buildSettingRow(
            iconPath: "assets/icons/awareness.svg",
            label: "awarenessSpiritual".tr,
            trailing: CustomToggleButton(
              value: false, // always OFF
              onChanged: (_) {}, // disabled
            ),
          ),
          _buildSettingRow(
            iconPath: "assets/icons/community-meeting.svg",
            label: "communityCulturalObservance".tr,
            trailing: CustomToggleButton(
              value: false, // always OFF
              onChanged: (_) {}, // disabled
            ),
          ),
          _buildSettingRow(
            iconPath: "assets/icons/saint-basil-cathedral.svg",
            label: "ursLocalSaintsCommemorations".tr,
            trailing: CustomToggleButton(
              value: false, // always OFF
              onChanged: (_) {}, // disabled
            ),
          ),

          /// Calendar Settings Section
          _buildSectionHeader("calendarSettings".tr),
          // Replace the calendar correction section with this
          Obx(() {
            final controller = Get.find<CalendarSettingsController>();
            final isAuto = controller.correctionMode.value == 'auto';

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Calendar Correction Label with Icon
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 23,
                        height: 25,
                        child: Center(
                          child: SvgPicture.asset(
                            "assets/icons/edit-alt.svg",
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        "calendarCorrection".tr,
                        style: const TextStyle(
                          fontFamily: 'Pontano Sans',
                          fontWeight: FontWeight.w500,
                          fontSize: 14,
                          height: 1.2,
                          letterSpacing: -0.02,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Auto Radio Button
                  Padding(
                    padding: const EdgeInsets.only(left: 35),
                    child: Row(
                      children: [
                        Radio<String>(
                          value: 'auto',
                          groupValue: controller.correctionMode.value,
                          onChanged: (value) {
                            if (value != null) {
                              controller.updateCorrectionMode(value);
                            }
                          },
                          activeColor: TColors.primary,
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                          visualDensity:
                              const VisualDensity(horizontal: -3, vertical: -3),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          "Auto",
                          style: TextStyle(
                            fontFamily: 'Pontano Sans',
                            fontWeight: FontWeight.w400,
                            fontSize: 14,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),
                  // Manual Radio Button with Dropdown
                  Padding(
                    padding: const EdgeInsets.only(left: 35),
                    child: Row(
                      children: [
                        Radio<String>(
                          value: 'manual',
                          groupValue: controller.correctionMode.value,
                          onChanged: (value) {
                            if (value != null) {
                              controller.updateCorrectionMode(value);
                            }
                          },
                          activeColor: TColors.primary,
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                          visualDensity:
                              const VisualDensity(horizontal: -3, vertical: -3),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          "Manual",
                          style: TextStyle(
                            fontFamily: 'Pontano Sans',
                            fontWeight: FontWeight.w400,
                            fontSize: 14,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(width: 105),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            border: Border.all(
                                color: isAuto
                                    ? Colors.grey.withOpacity(0.3)
                                    : TColors.primary.withOpacity(0.3)),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<int>(
                              value: controller.manualOffset.value,
                              isDense: true,
                              icon: Icon(
                                Icons.keyboard_arrow_down,
                                color: isAuto ? Colors.grey : TColors.primary,
                                size: 20,
                              ),
                              style: TextStyle(
                                fontFamily: 'Pontano Sans',
                                fontWeight: FontWeight.w500,
                                fontSize: 12,
                                color: isAuto ? Colors.grey : Colors.black,
                              ),
                              items: controller.offsetOptions.map((int offset) {
                                return DropdownMenuItem<int>(
                                  value: offset,
                                  child: Text(
                                      controller.getOffsetDisplayText(offset)),
                                );
                              }).toList(),
                              onChanged: isAuto || controller.isLoading.value
                                  ? null
                                  : (int? newValue) {
                                      if (newValue != null &&
                                          newValue !=
                                              controller.selectedOffset.value) {
                                        controller.updateManualOffset(newValue);
                                      }
                                    },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),

          Obx(() => controller.isLoading.value
              ? const Padding(
                  padding: EdgeInsets.only(top: 16),
                  child: Center(
                    child: SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                )
              : const SizedBox.shrink()),
        ],
      ),
    );
  }
}
