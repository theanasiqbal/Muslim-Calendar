// import 'package:flutter/material.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:get/get.dart';
// import '../../../common/widgets/CustomGraidentLine.dart';
// import '../../../common/widgets/CustomToggleButton.dart';
// import '../../../common/widgets/custom_app_bar.dart';
// import '../../../utils/constants/colors.dart';

// class CalendarSettingsScreen extends StatefulWidget {
//   const CalendarSettingsScreen({super.key});

//   @override
//   State<CalendarSettingsScreen> createState() => _CalendarSettingsScreenState();
// }

// class _CalendarSettingsScreenState extends State<CalendarSettingsScreen> {
//   bool isMuslimHolidaysEnabled = true;

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: CustomAppBar(
//         title: '',
//         showLeading: true,
//         showSearch: false,
//         showOtherIcons: false,
//         onLeadingTap: () => Get.back(),
//       ),
//       body: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Calendar Title
//           const Center(
//             child: Text(
//               'Calendar',
//               style: TextStyle(
//                 fontFamily: 'Pontano Sans', // your custom font family
//                 fontWeight: FontWeight.w500, // medium weight
//                 fontSize: 14, // set font size
//                 height: 2, // line height (relative to font size)
//                 letterSpacing: 0,
//                 color: Color.fromRGBO(0, 0, 0, 1), // custom color
//               ),
//             ),
//           ),
//           const SizedBox(height: 24),

//           // User Info with TextSpan
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 24.0),
//             child: RichText(
//               text: TextSpan(
//                 children: [
//                   // Lift Iqra text slightly higher
//                   WidgetSpan(
//                     alignment: PlaceholderAlignment.baseline,
//                     baseline: TextBaseline.alphabetic,
//                     child: Transform.translate(
//                       offset: const Offset(0, -6), // move up by 2px
//                       child: const Text(
//                         'Iqra ',
//                         style: TextStyle(
//                           fontFamily: 'Pontano Sans',
//                           fontWeight: FontWeight.w700,
//                           fontSize: 20,
//                           height: 1, // better for vertical spacing
//                           letterSpacing: -0.038,
//                           color: TColors.primary,
//                         ),
//                       ),
//                     ),
//                   ),
//                   const TextSpan(
//                     text: '(iqranazir00@gmail.com)',
//                     style: TextStyle(
//                       fontFamily: 'Pontano Sans',
//                       fontWeight: FontWeight.w400,
//                       fontSize: 20,
//                       height: 1,
//                       letterSpacing: -0.038,
//                       color: Color.fromRGBO(157, 157, 157, 1),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),

//           const SizedBox(height: 8),

//           // Gradient line
//           const Padding(
//             padding: EdgeInsets.symmetric(horizontal: 15.0),
//             child: CustomGradientLine(),
//           ),

//           const SizedBox(height: 31),

//           // Muslim Holidays Section
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 24),
//             child: Row(
//               children: [
//                 // SVG icon from assets
//                 SvgPicture.asset(
//                   "assets/icons/muslimHolidays.svg", // Your SVG file
//                   height: 23,
//                   width: 35,
//                 ),

//                 const SizedBox(width: 11),

//                 // Text
//                 Expanded(
//                   child: Transform.translate(
//                     offset: const Offset(0, 7), // pushes text down by 2px
//                     child: const Text(
//                       'Muslim Holidays',
//                       style: TextStyle(
//                         fontFamily: 'Pontano Sans',
//                         fontWeight: FontWeight.w500,
//                         fontSize: 14,
//                         height: 1.2,
//                         letterSpacing: -0.02,
//                         color: Color.fromRGBO(0, 0, 0, 1),
//                       ),
//                     ),
//                   ),
//                 ),

//                 // Custom Radio styled like toggle
//                 CustomToggleButton(
//                   value: isMuslimHolidaysEnabled,
//                   onChanged: (val) {
//                     setState(() => isMuslimHolidaysEnabled = val);
//                   },
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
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
  final CalendarSettingsController controller =
      Get.put(CalendarSettingsController());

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
          // Calendar Title
          const Center(
            child: Text(
              'Calendar',
              style: TextStyle(
                fontFamily: 'Pontano Sans',
                fontWeight: FontWeight.w500,
                fontSize: 14,
                height: 2,
                letterSpacing: 0,
                color: Color.fromRGBO(0, 0, 0, 1),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // User Info with TextSpan
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: RichText(
              text: TextSpan(
                children: [
                  // Lift Iqra text slightly higher
                  WidgetSpan(
                    alignment: PlaceholderAlignment.baseline,
                    baseline: TextBaseline.alphabetic,
                    child: Transform.translate(
                      offset: const Offset(0, -6),
                      child: const Text(
                        'Iqra ',
                        style: TextStyle(
                          fontFamily: 'Pontano Sans',
                          fontWeight: FontWeight.w700,
                          fontSize: 20,
                          height: 1,
                          letterSpacing: -0.038,
                          color: TColors.primary,
                        ),
                      ),
                    ),
                  ),
                  const TextSpan(
                    text: '(iqranazir00@gmail.com)',
                    style: TextStyle(
                      fontFamily: 'Pontano Sans',
                      fontWeight: FontWeight.w400,
                      fontSize: 20,
                      height: 1,
                      letterSpacing: -0.038,
                      color: Color.fromRGBO(157, 157, 157, 1),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 8),

          // Gradient line
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 15.0),
            child: CustomGradientLine(),
          ),

          const SizedBox(height: 31),

          // Muslim Holidays Section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                // SVG icon from assets
                SvgPicture.asset(
                  "assets/icons/muslimHolidays.svg",
                  height: 23,
                  width: 35,
                ),

                const SizedBox(width: 11),

                // Text
                Expanded(
                  child: Transform.translate(
                    offset: const Offset(0, 7),
                    child: const Text(
                      'Muslim Holidays',
                      style: TextStyle(
                        fontFamily: 'Pontano Sans',
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                        height: 1.2,
                        letterSpacing: -0.02,
                        color: Color.fromRGBO(0, 0, 0, 1),
                      ),
                    ),
                  ),
                ),

                // Custom Radio styled like toggle
                CustomToggleButton(
                  value: isMuslimHolidaysEnabled,
                  onChanged: (val) {
                    setState(() => isMuslimHolidaysEnabled = val);
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Calendar Correction Section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                // Calendar correction icon
                SvgPicture.asset(
                  "assets/icons/muslimHolidays.svg",
                  height: 23,
                  width: 35,
                ),

                const SizedBox(width: 11),

                // Text
                Expanded(
                  child: Transform.translate(
                    offset: const Offset(0, 7),
                    child: const Text(
                      'Calendar Correction',
                      style: TextStyle(
                        fontFamily: 'Pontano Sans',
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                        height: 1.2,
                        letterSpacing: -0.02,
                        color: Color.fromRGBO(0, 0, 0, 1),
                      ),
                    ),
                  ),
                ),

                // Dropdown for offset selection
                Obx(() => Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        border:
                            Border.all(color: TColors.primary.withOpacity(0.3)),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int>(
                          value: controller.selectedOffset.value,
                          isDense: true,
                          icon: Icon(
                            Icons.keyboard_arrow_down,
                            color: TColors.primary,
                            size: 20,
                          ),
                          style: const TextStyle(
                            fontFamily: 'Pontano Sans',
                            fontWeight: FontWeight.w500,
                            fontSize: 12,
                            color: Color.fromRGBO(0, 0, 0, 1),
                          ),
                          items: controller.offsetOptions.map((int offset) {
                            return DropdownMenuItem<int>(
                              value: offset,
                              child: Text(
                                controller.getOffsetDisplayText(offset),
                                style: const TextStyle(
                                  fontFamily: 'Pontano Sans',
                                  fontWeight: FontWeight.w500,
                                  fontSize: 12,
                                  color: Color.fromRGBO(0, 0, 0, 1),
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: controller.isLoading.value
                              ? null
                              : (int? newValue) {
                                  if (newValue != null &&
                                      newValue !=
                                          controller.selectedOffset.value) {
                                    controller
                                        .updateCalendarCorrection(newValue);
                                  }
                                },
                        ),
                      ),
                    )),
              ],
            ),
          ),

          // Loading indicator
          Obx(() => controller.isLoading.value
              ? const Padding(
                  padding: EdgeInsets.only(top: 16),
                  child: Center(
                    child: SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    ),
                  ),
                )
              : const SizedBox.shrink()),
        ],
      ),
    );
  }
}
