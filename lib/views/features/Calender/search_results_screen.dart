// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:intl/intl.dart';
// import 'package:hijri/hijri_calendar.dart';
// import 'package:muslim_calendar/controllers/commonControllers/search_controller.dart';
// import 'package:muslim_calendar/views/features/Calender/event_details_screen.dart';
// import '../../../controllers/commonControllers/hijri_adjustment_controller.dart';
// import '../../../utils/constants/colors.dart';
// import '../../../common/widgets/custom_app_bar.dart';
// import '../../../models/event_model_response.dart';
// import '../../../controllers/commonControllers/islamic_events_package_controller.dart'; // ✅ HijriEvent model

// class SearchResultsScreen extends StatelessWidget {
//   const SearchResultsScreen({super.key});

//   // Helper method to get adjusted Hijri date with offset
//   HijriCalendar _getAdjustedHijriDate(DateTime gregorianDate) {
//     try {
//       final hijriAdjustmentController = Get.find<HijriAdjustmentController>();
//       final offset = hijriAdjustmentController.offset;
//       final adjustedDate = gregorianDate.add(Duration(days: offset));
//       return HijriCalendar.fromDate(adjustedDate);
//     } catch (e) {
//       return HijriCalendar.fromDate(gregorianDate);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final SearchControllerForEvents searchController =
//         Get.find<SearchControllerForEvents>();

//     return Scaffold(
//       backgroundColor: TColors.white,
//       appBar: CustomAppBar(
//         title: "",
//         showLeading: true,
//         showSearch: true,
//         showOtherIcons: false,
//         onLeadingTap: () {
//           Get.back();
//           searchController.clearSearch();
//         },
//       ),
//       body: Obx(() {
//         if (searchController.isLoading.value) {
//           return const Center(
//             child: CircularProgressIndicator(color: TColors.primary),
//           );
//         }

//         if (searchController.searchQuery.value.isEmpty) {
//           return _buildEmptyState(
//             icon: Icons.search,
//             title: "Search for events",
//             subtitle: "Type in the search bar to find your events",
//           );
//         }

//         if (searchController.searchResults.isEmpty) {
//           return _buildEmptyState(
//             icon: Icons.search_off,
//             title: "No events found",
//             subtitle: 'No events match "${searchController.searchQuery.value}"',
//           );
//         }

//         return ListView.builder(
//           padding: const EdgeInsets.all(16),
//           itemCount: searchController.searchResults.length,
//           itemBuilder: (context, index) {
//             final event = searchController.searchResults[index];
//             return _buildEventItem(
//               context,
//               event,
//               searchController,
//             );
//           },
//         );
//       }),
//     );
//   }

//   Widget _buildEmptyState({
//     required IconData icon,
//     required String title,
//     required String subtitle,
//   }) {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Icon(icon, size: 80, color: TColors.borderPrimary),
//           const SizedBox(height: 16),
//           Text(
//             title,
//             style: const TextStyle(
//               fontFamily: 'PublicSans',
//               fontSize: 18,
//               fontWeight: FontWeight.w600,
//               color: TColors.darkerGrey,
//             ),
//           ),
//           const SizedBox(height: 8),
//           Text(
//             subtitle,
//             style: const TextStyle(
//               fontFamily: 'PublicSans',
//               fontSize: 14,
//               fontWeight: FontWeight.w400,
//               color: TColors.grey,
//             ),
//             textAlign: TextAlign.center,
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildEventItem(
//     BuildContext context,
//     dynamic event,
//     SearchControllerForEvents controller,
//   ) {
//     final bool isHijriEvent = event is HijriEvent;

//     final String title = event.title ?? "Untitled";
//     final String description = (event.description ?? "").toString();
//     final bool isAllDay = event.isAllDay ?? true;
//     final String eventType = (event.eventType ?? "islamic").toString();

//     final eventColor = controller.getEventColor(eventType);

//     DateTime? date = isHijriEvent ? event.date : (event as Event).date;
//     HijriCalendar? hijriDate;

//     if (date != null) {
//       hijriDate = _getAdjustedHijriDate(date);
//     } else if (isHijriEvent) {
//       hijriDate = HijriCalendar()
//         ..hDay = event.day
//         ..hMonth = event.month
//         ..hYear = HijriCalendar.now().hYear;
//     }

//     return Container(
//       margin: const EdgeInsets.only(bottom: 16),
//       child: InkWell(
//         onTap: () {
//           controller.deactivateSearch();
//           if (!isHijriEvent) {
//             Get.to(() => EventDetailsScreen(
//                   event: event,
//                   eventColor: eventColor,
//                 ));
//           } else {
//             Get.to(() => EventDetailsScreen(
//                   hijriEvent: event,
//                   eventColor: eventColor,
//                 ));
//           }
//         },
//         borderRadius: BorderRadius.circular(12),
//         child: Container(
//           padding: const EdgeInsets.all(16),
//           decoration: BoxDecoration(
//             color: TColors.white,
//             borderRadius: BorderRadius.circular(12),
//             border: Border.all(
//               color: TColors.borderPrimary.withOpacity(0.1),
//             ),
//             boxShadow: [
//               BoxShadow(
//                 color: TColors.darkerGrey.withOpacity(0.05),
//                 blurRadius: 8,
//                 offset: const Offset(0, 2),
//               ),
//             ],
//           ),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // Date header
//               if (date != null)
//                 Container(
//                   padding:
//                       const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
//                   decoration: BoxDecoration(
//                     color: TColors.borderPrimary.withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(6),
//                   ),
//                   child: Text(
//                     '${DateFormat('EEEE').format(date).toUpperCase()} — ${DateFormat('d MMM y').format(date).toUpperCase()}',
//                     style: const TextStyle(
//                       fontFamily: 'PublicSans',
//                       fontSize: 12,
//                       fontWeight: FontWeight.w600,
//                       color: TColors.darkerGrey,
//                       letterSpacing: 0.5,
//                     ),
//                   ),
//                 ),

//               const SizedBox(height: 12),

//               Row(
//                 children: [
//                   // Event type indicator
//                   Container(
//                     width: 12,
//                     height: 12,
//                     decoration: BoxDecoration(
//                       color: eventColor,
//                       borderRadius: BorderRadius.circular(6),
//                     ),
//                   ),
//                   const SizedBox(width: 12),

//                   // Event details
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           title,
//                           style: const TextStyle(
//                             fontFamily: 'PublicSans',
//                             fontSize: 16,
//                             fontWeight: FontWeight.w600,
//                             color: TColors.textSecondary,
//                             height: 1.2,
//                           ),
//                         ),
//                         const SizedBox(height: 4),
//                         if (hijriDate != null)
//                           Text(
//                             '${hijriDate.hDay} ${hijriDate.getLongMonthName()}, ${hijriDate.hYear} H',
//                             style: const TextStyle(
//                               fontFamily: 'PublicSans',
//                               fontSize: 13,
//                               fontWeight: FontWeight.w500,
//                               color: TColors.darkerGrey,
//                               height: 1.3,
//                             ),
//                           ),
//                         // ✅ Simple Text instead of Container for time
//                         Text(
//                           isAllDay
//                               ? 'All-day'
//                               : (isHijriEvent
//                                   ? 'Hijri only'
//                                   : (event.time ?? 'No time')),
//                           style: TextStyle(
//                             fontFamily: 'PublicSans',
//                             fontSize: 13,
//                             fontWeight: FontWeight.w500,
//                             color: eventColor,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:muslim_calendar/controllers/commonControllers/search_controller.dart';
import 'package:muslim_calendar/views/features/Calender/event_details_screen.dart';
import '../../../controllers/commonControllers/hijri_adjustment_controller.dart';
import '../../../utils/constants/colors.dart';
import '../../../common/widgets/custom_app_bar.dart';
import '../../../models/events/getEventResponseModel.dart'; // ✅ Import real model
import '../../../controllers/commonControllers/islamic_events_package_controller.dart'; // ✅ HijriEvent model

class SearchResultsScreen extends StatelessWidget {
  const SearchResultsScreen({super.key});

  // Helper method to get adjusted Hijri date with offset
  HijriCalendar _getAdjustedHijriDate(DateTime gregorianDate) {
    try {
      final hijriAdjustmentController = Get.find<HijriAdjustmentController>();
      final offset = hijriAdjustmentController.offset;
      final adjustedDate = gregorianDate.add(Duration(days: offset));
      return HijriCalendar.fromDate(adjustedDate);
    } catch (e) {
      return HijriCalendar.fromDate(gregorianDate);
    }
  }

  @override
  Widget build(BuildContext context) {
    final SearchControllerForEvents searchController =
        Get.find<SearchControllerForEvents>();

    return Scaffold(
      backgroundColor: TColors.white,
      appBar: CustomAppBar(
        title: "",
        showLeading: true,
        showSearch: true,
        showOtherIcons: false,
        onLeadingTap: () {
          Get.back();
          searchController.clearSearch();
        },
      ),
      body: Obx(() {
        if (searchController.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: TColors.primary),
          );
        }

        if (searchController.searchQuery.value.isEmpty) {
          return _buildEmptyState(
            icon: Icons.search,
            title: "Search for events",
            subtitle: "Type in the search bar to find your events",
          );
        }

        if (searchController.searchResults.isEmpty) {
          return _buildEmptyState(
            icon: Icons.search_off,
            title: "No events found",
            subtitle: 'No events match "${searchController.searchQuery.value}"',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: searchController.searchResults.length,
          itemBuilder: (context, index) {
            final event = searchController.searchResults[index];
            return _buildEventItem(
              context,
              event,
              searchController,
            );
          },
        );
      }),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 80, color: TColors.borderPrimary),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'PublicSans',
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: TColors.darkerGrey,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: const TextStyle(
              fontFamily: 'PublicSans',
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: TColors.grey,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildEventItem(
    BuildContext context,
    dynamic event,
    SearchControllerForEvents controller,
  ) {
    final bool isHijriEvent = event is HijriEvent;
    final bool isDatumEvent = event is Datum;

    // ✅ Extract data based on event type
    String title = "";
    String description = "";
    String location = "";
    bool isAllDay = true;
    String eventType = "islamic";
    DateTime? date;

    if (isDatumEvent) {
      // Handle Datum (real API events)
      title = event.title ?? "Untitled";
      description = event.description ?? "";
      location = event.location?.name ?? "";
      isAllDay = event.isAllDay;
      eventType = event.eventType ?? "islamic";
      date = event.eventDate;
    } else if (isHijriEvent) {
      // Handle HijriEvent
      title = event.title ?? "Untitled";
      description = event.description ?? "";
      location = "";
      isAllDay = true;
      eventType = "islamic";
      date = event.date;
    }

    final eventColor = controller.getEventColor(eventType);

    HijriCalendar? hijriDate;

    if (date != null) {
      hijriDate = _getAdjustedHijriDate(date);
    } else if (isHijriEvent) {
      hijriDate = HijriCalendar()
        ..hDay = event.day
        ..hMonth = event.month
        ..hYear = HijriCalendar.now().hYear;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: () {
          controller.deactivateSearch();
          if (isDatumEvent) {
            // ✅ Navigate with Datum event
            Get.to(() => EventDetailsScreen(
                  event: event, // Use datumEvent parameter
                  eventColor: eventColor,
                ));
          } else if (isHijriEvent) {
            Get.to(() => EventDetailsScreen(
                  hijriEvent: event,
                  eventColor: eventColor,
                ));
          }
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: TColors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: TColors.borderPrimary.withOpacity(0.1),
            ),
            boxShadow: [
              BoxShadow(
                color: TColors.darkerGrey.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Date header
              if (date != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                  decoration: BoxDecoration(
                    color: TColors.borderPrimary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '${DateFormat('EEEE').format(date).toUpperCase()} — ${DateFormat('d MMM y').format(date).toUpperCase()}',
                    style: const TextStyle(
                      fontFamily: 'PublicSans',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: TColors.darkerGrey,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),

              const SizedBox(height: 12),

              Row(
                children: [
                  // Event type indicator
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: eventColor,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Event details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontFamily: 'PublicSans',
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: TColors.textSecondary,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        if (hijriDate != null)
                          Text(
                            '${hijriDate.hDay} ${hijriDate.getLongMonthName()}, ${hijriDate.hYear} H',
                            style: const TextStyle(
                              fontFamily: 'PublicSans',
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: TColors.darkerGrey,
                              height: 1.3,
                            ),
                          ),
                        // ✅ Updated time display for Datum events
                        Text(
                          _getTimeDisplay(
                              event, isAllDay, isHijriEvent, isDatumEvent),
                          style: TextStyle(
                            fontFamily: 'PublicSans',
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: eventColor,
                          ),
                        ),
                        // ✅ Show location if available
                        if (location.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              '📍 $location',
                              style: const TextStyle(
                                fontFamily: 'PublicSans',
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                                color: TColors.grey,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ✅ Helper method to get time display
  String _getTimeDisplay(
      dynamic event, bool isAllDay, bool isHijriEvent, bool isDatumEvent) {
    if (isAllDay) {
      return 'All-day';
    }

    if (isHijriEvent) {
      return 'Hijri only';
    }

    if (isDatumEvent) {
      final datumEvent = event as Datum;
      if (datumEvent.eventTime != null && datumEvent.eventTime!.isNotEmpty) {
        // Parse the time format "21:33:15.127Z" or similar
        try {
          final timeStr = datumEvent.eventTime!.replaceAll('Z', '');
          final timeParts = timeStr.split(':');
          if (timeParts.length >= 2) {
            final hour = int.parse(timeParts[0]);
            final minute = int.parse(timeParts[1]);
            final timeOfDay = TimeOfDay(hour: hour, minute: minute);
            return timeOfDay.format(Get.context!);
          }
        } catch (e) {
          print('Error parsing time: $e');
        }
      }
      return 'No time set';
    }

    return 'No time';
  }
}
