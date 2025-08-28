import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';
import 'package:muslim_calendar/views/features/Calender/calender_settings_screen.dart';
import '../../../common/widgets/CustomGraidentLine.dart';
import '../../../common/widgets/custom_app_bar.dart';
import '../../../common/widgets/viewTypeSelector.dart';
import '../../../controllers/commonControllers/ViewTypeController.dart';
import '../../../controllers/features/calenderController.dart';
import '../../../utils/constants/colors.dart';

class CompactCalendar extends StatelessWidget {
  final HijriCalendarController controller = Get.put(HijriCalendarController());
  final ViewTypeController viewTypeController = Get.put(ViewTypeController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: "1447",
        showLeading: true,
        showSearch: true,
        onLeadingTap: () {
          // viewTypeController.setViewType('');
          // Get.clearRouteTree();
          Get.back();
        },
        onViewTypeTap: () {
          showViewTypeMenu(Get.context!);
        },
        onInfoTap: () {
          Get.to(() => const CalendarSettingsScreen()); // Navigate to settings
        },
      ),
      body: Column(
        children: [
          // Week Days Row
          _buildCurrentWeekCalendar(),

          // Time and Month Header
          _buildHeader(),

          // 24 hour day List
          _buildAllDayEvents(),

          // Time Slots
          Expanded(child: _buildTimeSlots()),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final hijri = HijriCalendar.now(); // Get current Hijri date
    final gregorian = DateTime.now(); // Get current Gregorian date

    return Padding(
      padding:
          const EdgeInsets.only(bottom: 12.0, top: 24, left: 20, right: 20),
      child: Column(
        children: [
          // Current time (e.g., "9:41 AM")
          // Text(
          //   DateFormat('h:mm a').format(gregorian),
          //   style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          // ),
          // const SizedBox(height: 8),
          // // Hijri month name (e.g., "Dhu al-Qadah")
          // Text(
          //   hijri.getLongMonthName(),
          //   style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          // ),
          // const SizedBox(height: 8),
          // Full date in format "Friday-14 Dhu al-Qidah, 1446 H"
          Text(
            '${DateFormat('EEEE').format(gregorian)}-${hijri.hDay} ${hijri.getLongMonthName()}, ${hijri.hYear} H',
            style: const TextStyle(fontSize: 18, fontFamily: 'PublicSans'),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentWeekCalendar() {
    final today = DateTime.now();
    final currentHijri = HijriCalendar.fromDate(today);

    // Get the start of week (Sunday)
    final startOfWeek = today.subtract(Duration(days: today.weekday % 7));

    return Column(
      children: [
        // Weekday letters row
        const SizedBox(
          height: 16,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(7, (index) {
            final currentDate = startOfWeek.add(Duration(days: index));
            final isToday = DateUtils.isSameDay(currentDate, today);

            return Text(
              DateFormat('E').format(currentDate)[0], // First letter only
              style: TextStyle(
                fontSize: 14,
                color: isToday ? TColors.primary : TColors.black,
                fontWeight: FontWeight.bold,
              ),
            );
          }),
        ),

        const SizedBox(
          height: 10,
        ),
        const CustomGradientLine(),
        const SizedBox(
          height: 10,
        ),
        // Dates row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(7, (index) {
            final currentDate = startOfWeek.add(Duration(days: index));
            final dayHijri = HijriCalendar.fromDate(currentDate);
            final isToday = DateUtils.isSameDay(currentDate, today);

            return Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              // mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: isToday ? TColors.primary : null,
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: Center(
                    child: Text(
                      '${dayHijri.hDay}',
                      style: TextStyle(
                        color: isToday ? TColors.white : null,
                        fontSize: 12,
                        fontFamily: 'PublicSans',
                      ),
                    ),
                  ),
                ),
                Text(
                  '${currentDate.day}',
                  style: const TextStyle(
                      fontFamily: 'PublicSans',
                      fontSize: 10,
                      color: Colors.grey),
                ),
              ],
            );
          }),
        ),
      ],
    );
  }

  Widget _buildAllDayEvents() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const Text(
            'all-day',
            style: TextStyle(color: TColors.black),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              width: double.infinity,
              decoration: BoxDecoration(
                color: TColors.primary.withValues(alpha: .6),
                borderRadius: BorderRadius.circular(50),
              ),
              child: Row(
                spacing: 5,
                children: [
                  Container(
                    height: 10,
                    width: 10,
                    decoration: BoxDecoration(
                      color: TColors.allDayEvent,
                      borderRadius: BorderRadius.circular(50),
                    ),
                  ),
                  const Text(
                    'Muharram',
                    style: TextStyle(fontFamily: "PublicSans"),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeSlots() {
    return ListView.builder(
      padding: const EdgeInsets.only(left: 16),
      itemCount: 24, // 24 hours
      itemBuilder: (context, index) {
        // Convert 24-hour index to 12-hour format
        final hour = index % 12 == 0 ? 12 : index % 12;
        final period = index < 12 ? 'AM' : 'PM';

        return SizedBox(
          height: 60,
          child: Row(
            children: [
              Text(
                '$hour $period', // e.g., "12 AM", "1 AM"..."12 PM", "1 PM"
                style: const TextStyle(color: TColors.black),
              ),
              const Expanded(child: CustomGradientLine()),
            ],
          ),
        );
      },
    );
  }
}
