// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:muslim_calendar/controllers/commonControllers/islamic_events_package_controller.dart';
// import 'package:muslim_calendar/models/event_model_response.dart';

// class SearchControllerForEvents extends GetxController {
//   final TextEditingController textController = TextEditingController();

//   // Observable variables
//   var isSearchActive = false.obs;
//   var searchQuery = ''.obs;
//   var searchResults = <dynamic>[].obs; // can hold both Event + HijriEvent
//   var isLoading = false.obs;

//   // All events data
//   var allEvents = <dynamic>[].obs; // merged list

//   late IslamicEventsController islamicEventsController;

//   @override
//   void onInit() {
//     super.onInit();
//     islamicEventsController = Get.put(IslamicEventsController());
//     loadAllEvents();
//   }

//   @override
//   void onClose() {
//     textController.dispose();
//     super.onClose();
//   }

//   // Load both normal + hijri events
//   void loadAllEvents() {
//     final normalEvents = EventsDataService.getSampleEvents();
//     final hijriEvents = islamicEventsController.events;

//     // ✅ Merge both into one list
//     allEvents.value = [
//       ...normalEvents,
//       ...hijriEvents,
//     ];
//   }

//   // Toggle search bar
//   void toggleSearch() {
//     isSearchActive.value = !isSearchActive.value;
//     if (!isSearchActive.value) {
//       clearSearch();
//     }
//   }

//   // ✅ NEW: Deactivate search (for navigation to other screens)
//   void deactivateSearch() {
//     isSearchActive.value = false;
//     // Don't clear search data when just deactivating
//   }

//   // ✅ NEW: Activate search (when returning to search screen)
//   void activateSearch() {
//     isSearchActive.value = true;
//   }

//   // Clear search
//   void clearSearch() {
//     textController.clear();
//     searchQuery.value = '';
//     searchResults.clear();
//   }

//   // Handle search input
//   void onSearchChanged(String query) {
//     searchQuery.value = query;
//     if (query.isEmpty) {
//       searchResults.clear();
//       return;
//     }
//     performSearch(query);
//   }

//   // Perform search on both event types
//   void performSearch(String query) {
//     isLoading.value = true;

//     try {
//       final results = allEvents.where((event) {
//         final titleMatch =
//             event.title.toLowerCase().contains(query.toLowerCase());

//         final descriptionMatch = (event.description ?? "")
//             .toLowerCase()
//             .contains(query.toLowerCase());

//         final locationMatch =
//             (event.location ?? "").toLowerCase().contains(query.toLowerCase());

//         return titleMatch || descriptionMatch || locationMatch;
//       }).toList();

//       // Sort: title matches > description > location > recent first
//       results.sort((a, b) {
//         final aTitle = a.title.toLowerCase().contains(query.toLowerCase());
//         final bTitle = b.title.toLowerCase().contains(query.toLowerCase());

//         if (aTitle && !bTitle) return -1;
//         if (!aTitle && bTitle) return 1;

//         // If both are HijriEvent (no date), push them below normal events
//         if (a is HijriEvent && b is! HijriEvent) return 1;
//         if (b is HijriEvent && a is! HijriEvent) return -1;

//         // If both have dates
//         if (a.date != null && b.date != null) {
//           return b.date!.compareTo(a.date!);
//         }

//         return 0;
//       });

//       searchResults.value = results;
//     } catch (e) {
//       print('Search error: $e');
//       searchResults.clear();
//     } finally {
//       isLoading.value = false;
//     }
//   }

//   // Get color for event type
//   Color getEventColor(String eventType) {
//     switch (eventType.toLowerCase()) {
//       case 'islamic':
//         return const Color(0xFF4CAF50); // Green
//       case 'family':
//         return const Color(0xFF2196F3); // Blue
//       case 'you':
//         return const Color(0xFFFF9800); // Orange
//       case 'noor':
//         return const Color(0xFF9C27B0); // Purple
//       default:
//         return const Color(0xFF757575); // Grey
//     }
//   }

//   // Navigate to results screen
//   void navigateToSearchResults() {
//     if (searchQuery.value.isNotEmpty) {
//       Get.toNamed('/search-results');
//     }
//   }

//   // Refresh both lists
//   void refreshEvents() {
//     loadAllEvents();
//     if (searchQuery.value.isNotEmpty) {
//       performSearch(searchQuery.value);
//     }
//   }
// }

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:muslim_calendar/controllers/commonControllers/islamic_events_package_controller.dart';
import 'package:muslim_calendar/controllers/features/event_controller/eventController.dart';
import 'package:muslim_calendar/models/events/getEventResponseModel.dart'; // ✅ Import the real model

class SearchControllerForEvents extends GetxController {
  final TextEditingController textController = TextEditingController();

  // Observable variables
  var isSearchActive = false.obs;
  var searchQuery = ''.obs;
  var searchResults = <dynamic>[].obs; // can hold both Datum + HijriEvent
  var isLoading = false.obs;

  // All events data
  var allEvents = <dynamic>[].obs; // merged list

  late IslamicEventsController islamicEventsController;

  @override
  void onInit() {
    super.onInit();
    islamicEventsController = Get.put(IslamicEventsController());

    // ✅ Try to listen to EventController changes
    try {
      final eventController = Get.find<EventController>();
      // Listen to changes in events list
      ever(eventController.events, (_) {
        print('EventController events changed, reloading...');
        loadAllEvents();
      });
    } catch (e) {
      print('EventController not found during init: $e');
    }

    loadAllEvents();
  }

  @override
  void onClose() {
    //textController.dispose();
    super.onClose();
  }

  // ✅ Load both real API events + hijri events
  void loadAllEvents() {
    // Get real events from EventController if available
    final realEvents = _getRealEvents();
    final hijriEvents = islamicEventsController.events;

    // ✅ Merge both into one list
    allEvents.value = [
      ...realEvents,
      ...hijriEvents,
    ];
  }

  // ✅ Helper method to get real events from EventController
  List<Datum> _getRealEvents() {
    try {
      // Try to find existing EventController
      final eventController = Get.find<EventController>();
      return eventController.events.value;
    } catch (e) {
      // If EventController doesn't exist, return empty list
      print('EventController not found: $e');
      return <Datum>[];
    }
  }

  // Toggle search bar
  void toggleSearch() {
    isSearchActive.value = !isSearchActive.value;
    if (!isSearchActive.value) {
      clearSearch();
    }
  }

  // ✅ NEW: Deactivate search (for navigation to other screens)
  void deactivateSearch() {
    isSearchActive.value = false;
    // Don't clear search data when just deactivating
  }

  // ✅ NEW: Activate search (when returning to search screen)
  void activateSearch() {
    isSearchActive.value = true;
  }

  // Clear search
  void clearSearch() {
    textController.clear();
    searchQuery.value = '';
    searchResults.clear();
  }

  // Handle search input
  void onSearchChanged(String query) {
    searchQuery.value = query;
    if (query.isEmpty) {
      searchResults.clear();
      return;
    }
    performSearch(query);
  }

  // ✅ Updated search logic for Datum + HijriEvent
  void performSearch(String query) {
    isLoading.value = true;

    try {
      final results = allEvents.where((event) {
        // Handle Datum events (real API events)
        if (event is Datum) {
          final titleMatch =
              (event.title ?? "").toLowerCase().contains(query.toLowerCase());

          final descriptionMatch = (event.description ?? "")
              .toLowerCase()
              .contains(query.toLowerCase());

          final notesMatch =
              (event.notes ?? "").toLowerCase().contains(query.toLowerCase());

          final locationMatch = (event.location?.name ?? "")
              .toLowerCase()
              .contains(query.toLowerCase());

          final cityMatch = (event.location?.city ?? "")
              .toLowerCase()
              .contains(query.toLowerCase());

          return titleMatch ||
              descriptionMatch ||
              notesMatch ||
              locationMatch ||
              cityMatch;
        }

        // Handle HijriEvent events
        else if (event is HijriEvent) {
          final titleMatch =
              (event.title ?? "").toLowerCase().contains(query.toLowerCase());

          final descriptionMatch = (event.description ?? "")
              .toLowerCase()
              .contains(query.toLowerCase());

          return titleMatch || descriptionMatch;
        }

        return false;
      }).toList();

      // ✅ Updated sorting logic for Datum + HijriEvent
      results.sort((a, b) {
        // Check title matches first
        bool aTitle = false;
        bool bTitle = false;

        if (a is Datum) {
          aTitle = (a.title ?? "").toLowerCase().contains(query.toLowerCase());
        } else if (a is HijriEvent) {
          aTitle = (a.title ?? "").toLowerCase().contains(query.toLowerCase());
        }

        if (b is Datum) {
          bTitle = (b.title ?? "").toLowerCase().contains(query.toLowerCase());
        } else if (b is HijriEvent) {
          bTitle = (b.title ?? "").toLowerCase().contains(query.toLowerCase());
        }

        if (aTitle && !bTitle) return -1;
        if (!aTitle && bTitle) return 1;

        // If both are HijriEvent (no date), push them below Datum events
        if (a is HijriEvent && b is! HijriEvent) return 1;
        if (b is HijriEvent && a is! HijriEvent) return -1;

        // If both have dates, sort by most recent
        DateTime? aDate = null;
        DateTime? bDate = null;

        if (a is Datum) aDate = a.eventDate;
        if (b is Datum) bDate = b.eventDate;

        if (aDate != null && bDate != null) {
          return bDate.compareTo(aDate);
        }

        return 0;
      });

      searchResults.value = results;
    } catch (e) {
      print('Search error: $e');
      searchResults.clear();
    } finally {
      isLoading.value = false;
    }
  }

  // Get color for event type
  Color getEventColor(String eventType) {
    switch (eventType.toLowerCase()) {
      case 'islamic':
      case 'prayer':
        return const Color(0xFF4CAF50); // Green
      case 'family':
      case 'personal':
        return const Color(0xFF2196F3); // Blue
      case 'you':
      case 'fasting':
        return const Color(0xFFFF9800); // Orange
      case 'noor':
      case 'charity':
        return const Color(0xFF9C27B0); // Purple
      case 'spiritual practice':
        return const Color(0xFF00BCD4); // Teal
      case 'other':
      default:
        return const Color(0xFF757575); // Grey
    }
  }

  // Navigate to results screen
  void navigateToSearchResults() {
    if (searchQuery.value.isNotEmpty) {
      Get.toNamed('/search-results');
    }
  }

  // ✅ Updated refresh method to reload real events
  void refreshEvents() {
    // Refresh real events from EventController
    try {
      final eventController = Get.find<EventController>();
      eventController.getEvents(); // Reload from API
    } catch (e) {
      print('Could not refresh events: $e');
    }

    // Reload all events
    loadAllEvents();

    // Re-perform search if there's a query
    if (searchQuery.value.isNotEmpty) {
      performSearch(searchQuery.value);
    }
  }
}
