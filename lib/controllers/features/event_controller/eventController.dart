import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:muslim_calendar/common/widgets/customSnackbar.dart';
import 'package:muslim_calendar/controllers/commonControllers/navController.dart';
import 'package:muslim_calendar/models/EventFormRequestModel.dart';
import 'package:muslim_calendar/models/events/createReminderRequestModel.dart';
import 'package:muslim_calendar/models/events/delete_response_model.dart';
import 'package:muslim_calendar/models/events/getEventRequesModel.dart';
import 'package:muslim_calendar/models/events/getReminderResponseModel.dart';
import 'package:muslim_calendar/utils/constants/colors.dart';
import 'package:muslim_calendar/views/features/Calender/CalenderViewsMainScreen.dart';
import 'package:muslim_calendar/views/features/nav_views.dart';

import '../../../models/custom_DropDownItemModel.dart';
import '../../../models/events/createEventRequestModel.dart';
import '../../../models/events/createEventResponseModel.dart';
import '../../../models/events/getEventResponseModel.dart';
import '../../../utils/constants/api_constants.dart';
import '../../../utils/helpers/user_preference.dart';
import '../../../utils/http/http_client.dart';

class EventController {
  final EventFormRequestModel model = EventFormRequestModel();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  var selectedEventType = ''.obs;
  var selectedRepeatType = ''.obs;
  var selectedAlertType = ''.obs;
  var selectedRepeatRecurring = ''.obs;
  final isRemainder = true.obs;
  final isLoading = false.obs;
  final showSignUpBanner = false.obs;
  var isDialogShowing = false.obs;

  var selectedEventTime = ''.obs;
  var selectedEventDate = ''.obs;
  var displayEventTime = ''.obs;

  var selectedEventStartDate = ''.obs;
  var selectedEventEndDate = ''.obs;

  final Rx<String> selectedReminderEndDate = ''.obs;
  RxString selectedEventRecurringEndDate = ''.obs;
  var selectedReminderType = ''.obs;

  var isRepeat = false.obs;
  var isAllDay = false.obs;
  var isReminderRepeat = true.obs;

  final RxList<Datum> events = <Datum>[].obs;
  final isLoadingEvents = false.obs;

  final RxList<DatumForRemainders> reminders = <DatumForRemainders>[].obs;
  final isLoadingReminders = false.obs;

  final List<DropdownItemModel> eventTypeOptions = [
    DropdownItemModel(label: 'Prayer', imagePath: ''),
    DropdownItemModel(label: 'Fasting', imagePath: ''),
    DropdownItemModel(label: 'Charity', imagePath: ''),
    DropdownItemModel(label: 'Spiritual Practice', imagePath: ''),
    DropdownItemModel(label: 'Personal', imagePath: ''),
    DropdownItemModel(label: 'Other', imagePath: ''),
  ];
  final List<DropdownItemModel> repeatTypeOptions = [
    DropdownItemModel(label: 'Never', imagePath: ''),
    DropdownItemModel(label: 'Everyday', imagePath: ''),
    DropdownItemModel(label: 'Every Week', imagePath: ''),
    DropdownItemModel(label: 'Every 2 Weeks', imagePath: ''),
    DropdownItemModel(label: 'Every Month', imagePath: ''),
    DropdownItemModel(label: 'Every Year', imagePath: ''),
    DropdownItemModel(label: 'Custom', imagePath: ''),
  ];
  final List<DropdownItemModel> recurringRepeatTypeOptions = [
    DropdownItemModel(label: 'End Recurring', imagePath: ''),
  ];
  final List<DropdownItemModel> alertTypeOptions = [
    DropdownItemModel(label: 'None', imagePath: ''),
    DropdownItemModel(label: 'At event time', imagePath: ''),
    DropdownItemModel(label: '5 minutes before', imagePath: ''),
    DropdownItemModel(label: '10 minutes before', imagePath: ''),
    DropdownItemModel(label: '15 minutes before', imagePath: ''),
    DropdownItemModel(label: '30 minutes before', imagePath: ''),
    DropdownItemModel(label: '1 hour before', imagePath: ''),
    DropdownItemModel(label: '1 Day before', imagePath: ''),
    DropdownItemModel(label: '1 week before', imagePath: ''),
  ];

  // Future<void> selectTime(BuildContext context) async {
  //   final TimeOfDay? picked = await showTimePicker(
  //     context: context,
  //     initialTime: TimeOfDay.now(),
  //     builder: (BuildContext context, Widget? child) {
  //       return Theme(
  //         data: Theme.of(context).copyWith(
  //           colorScheme: const ColorScheme.light(
  //             primary: TColors.primary,
  //             onPrimary: Colors.white,
  //             surface: Colors.white,
  //             onSurface: Colors.black,
  //           ),
  //         ),
  //         child: child!,
  //       );
  //     },
  //   );

  //   if (picked != null) {
  //     // Combine with current date
  //     final now = DateTime.now();
  //     final selectedDateTime = DateTime(
  //       now.year,
  //       now.month,
  //       now.day,
  //       picked.hour,
  //       picked.minute,
  //       now.second, // keep current seconds
  //       now.millisecond, // keep current ms
  //     );

  //     // Convert to UTC and format with ms + Z
  //     // Convert to formatted string without UTC shift
  //     final formatted = DateFormat("HH:mm:ss.SSS'Z'").format(selectedDateTime);

  //     // Save value
  //     selectedEventTime.value = formatted; // <-- saves "21:33:15.127Z"
  //   }
  // }

  Future<void> selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: TColors.primary,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      final now = DateTime.now();
      final selectedDateTime = DateTime(
        now.year,
        now.month,
        now.day,
        picked.hour,
        picked.minute,
        now.second,
        now.millisecond,
      );

      // --- For API (24-hour format with ms) ---
      final apiFormatted = DateFormat("HH:mm:ss.SSS")
          .format(selectedDateTime); // e.g. 21:33:15.127

      // --- For Display (12-hour format with AM/PM) ---
      final displayFormatted =
          DateFormat("hh:mm a").format(selectedDateTime); // e.g. 09:33 PM

      // Save both separately
      selectedEventTime.value = apiFormatted; // For sending to API
      displayEventTime.value = displayFormatted; // For showing in UI
    }
  }

  // Save form data to model
  Future<void> checkAccessToken() async {
    final token = UserPreferencesUtils.getAccessToken;

    if (token == null || token.isEmpty) {
      showSignUpBanner.value = true; // not logged in
    } else {
      showSignUpBanner.value = false; // logged in
    }
  }

  void _continuousAuthCheck() {
    final token = UserPreferencesUtils.getAccessToken;
    if (token == null || token.isEmpty) {
      showSignUpBanner.value = true;
    } else {
      showSignUpBanner.value = false;
      isDialogShowing.value = false; // Reset dialog state when logged in
    }
  }

  Future<void> createEvent({
    required TextEditingController eventTitle,
    required TextEditingController eventLocation,
    required TextEditingController eventTag,
    required TextEditingController eventNotes,
  }) async {
    try {
      // print('=== EVENT FORM VALUES ===');
      // print('Event Title: ${eventTitle.text}');
      // print('Event Location: ${eventLocation.text}');
      // print('Event Type: ${selectedEventType.value}');
      // print('Event Tag: ${eventTag.text}');
      // print('Event Notes: ${eventNotes.text}');
      // print('Repeat Type: ${selectedRepeatType.value}');
      // print('Alert Type: ${selectedAlertType.value}');
      // print('Repeat Recurring: ${selectedRepeatRecurring.value}');
      // print('Is Remainder: ${isRemainder.value}');
      // print('Event Time: ${selectedEventTime.value}');
      // print('Event Date: ${selectedEventDate.value}');
      // print('Start Date: ${selectedEventStartDate.value}');
      // print('End Date: ${selectedEventEndDate.value}');
      // print('Is Repeat: ${isRepeat.value}');
      // print('Is All Day: ${isAllDay.value}');
      // print('Is Reminder Repeat: ${isReminderRepeat.value}');
      // print('Show Sign Up Banner: ${showSignUpBanner.value}');

      // Add this check at the beginning
      _continuousAuthCheck();
      if (showSignUpBanner.value) {
        CustomSnackBar.showError(message: "Please login to create events");
        return;
      }
      isLoading.value = true;
      final deviceID = UserPreferencesUtils.getDeviceId;
      final city = UserPreferencesUtils.city;
      final country = UserPreferencesUtils.country;
      final longitude = UserPreferencesUtils.longitude;
      final latitude = UserPreferencesUtils.latitude;
      final requestModel = CreateEventRequestModel(
        deviceId: deviceID,
        title: eventTitle.text,
        eventType: selectedEventType.value,
        eventDate: selectedEventDate.value,
        eventTime: selectedEventTime.value,
        location: Location(
          type: 'Point',
          coordinates: [
            latitude!,
            longitude!,
          ],
          name: city,
          city: city,
          country: country,
        ),
        daysOfWeek: selectedRepeatType.value,

        // Optional fields
        isAllDay: isAllDay.value,
        startDate: selectedEventStartDate.value,
        endDate: selectedEventEndDate.value,
        alert: selectedAlertType.value,
        endRecurring: selectedRepeatRecurring.value,
        tags: eventTag.text,
        notes: eventNotes.text,
      );

      // API call using generic helper
      final responseModel = await THttpHelper.post<CreateEventResponseModel>(
        endpoint: ApiConstants.createEvent,
        requestData: requestModel.toJson(),
        fromJson: (json) => CreateEventResponseModel.fromJson(json),
      );

      CustomSnackBar.showSuccess(message: responseModel.message);
      eventTitle.clear();
      eventTag.clear();
      eventNotes.clear();

      selectedEventType.value = '';
      selectedEventDate.value = '';
      selectedEventTime.value = '';
      selectedEventStartDate.value = '';
      selectedEventEndDate.value = '';
      selectedRepeatType.value = '';
      selectedAlertType.value = '';
      selectedRepeatRecurring.value = '';
      isRemainder.value = true;
      isRepeat.value = false;
      isAllDay.value = false;
      isReminderRepeat.value = true;

      Get.offAll(() => NavViews());
    } catch (e) {
      isLoading.value = false;
      CustomSnackBar.showError(message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getEvents() async {
    try {
      isLoadingEvents.value = true;
      final deviceID = UserPreferencesUtils.getDeviceId;
      final accessToken = UserPreferencesUtils.getAccessToken;
      // 🚨 Skip API if user is not logged in
      if (accessToken == null || accessToken.isEmpty) {
        events.clear();
        return;
      }

      final requestModel = GetEventRequestModel(
        deviceId: deviceID ?? 'unknown-device',
      );

      // API call using generic helper
      final responseModel = await THttpHelper.post<GetEventResponseModel>(
        endpoint: ApiConstants
            .getEvents, // You'll need to add this to your ApiConstants
        requestData: requestModel.toJson(),
        fromJson: (json) => GetEventResponseModel.fromJson(json),
      );

      events.value = responseModel.data;
    } catch (e) {
      CustomSnackBar.showError(message: e.toString());
      events.clear();
    } finally {
      isLoadingEvents.value = false;
    }
  }

  Future<void> updateEvent({
    required String eventId,
    required TextEditingController eventTitle,
    required TextEditingController eventLocation,
    required TextEditingController eventTag,
    required TextEditingController eventNotes,
  }) async {
    try {
      isLoading.value = true;

      final city = UserPreferencesUtils.city;
      final country = UserPreferencesUtils.country;
      final longitude = UserPreferencesUtils.longitude;
      final latitude = UserPreferencesUtils.latitude;
      final deviceID = UserPreferencesUtils.getDeviceId;

      final requestModel = {
        "device_id": deviceID,
        "title": eventTitle.text,
        "description": eventNotes.text,
        "tags": eventTag.text,
        "alert": selectedAlertType.value,
        "location": {
          "id": 0,
          "type": "Point",
          "coordinates": [latitude!, longitude!],
          "name": city,
          "city": city,
          "country": country
        },
        "days_of_week": selectedRepeatType.value,
        "event_type": selectedEventType.value,
        "start_date": selectedEventStartDate.value,
        "end_date": selectedEventEndDate.value,
        "event_time": selectedEventTime.value,
        "event_date": selectedEventDate.value,
        "end_recurring": selectedRepeatRecurring.value,
        "is_all_day": isAllDay.value,
        "notes": eventNotes.text,
      };

      // API call using generic helper
      final responseModel = await THttpHelper.put<CreateEventResponseModel>(
        endpoint: '${ApiConstants.updateEvent}/$eventId',
        requestData: requestModel,
        fromJson: (json) => CreateEventResponseModel.fromJson(json),
      );

      CustomSnackBar.showSuccess(message: responseModel.message);

      // Navigate back to main calendar screen with delay for better UX
      await Future.delayed(const Duration(milliseconds: 500));

      // Close any open dialogs first
      if (Get.isDialogOpen ?? false) {
        Get.back(); // Close confirmation dialog
      }

      Get.offAll(() => NavViews());
    } catch (e) {
      print("Edit Error Mesg: $e");
      isLoading.value = false;
      CustomSnackBar.showError(message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteEvent({required String eventId}) async {
    try {
      isLoading.value = true;
      final deviceId = UserPreferencesUtils.getDeviceId;

      final requestData = {
        "device_id": deviceId,
      };

      // Pass the fromJson function
      await THttpHelper.delete(
        endpoint: '${ApiConstants.deleteEvent}/$eventId',
        requestData: requestData,
        fromJson: (json) => DeleteResponse.fromJson(json), // <-- Add this line
      );

      CustomSnackBar.showSuccess(message: 'Event deleted successfully');

      // Navigate back to main calendar screen with delay for better UX
      await Future.delayed(const Duration(milliseconds: 500));

      // Close any open dialogs first
      if (Get.isDialogOpen ?? false) {
        Get.back(); // Close confirmation dialog
      }

      // Option 2: Direct navigation to main calendar (uncomment if preferred)
      Get.offAll(() => NavViews());
    } catch (e) {
      isLoading.value = false;
      CustomSnackBar.showError(message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> createReminder({
    required TextEditingController eventReminder,
    required TextEditingController eventNotes,
  }) async {
    try {
      // Add this check at the beginning
      _continuousAuthCheck();
      if (showSignUpBanner.value) {
        CustomSnackBar.showError(message: "Please login to create reminders");
        return;
      }
      // print('=== Reminder FORM VALUES ===');
      print('Reminder Title: ${eventReminder.text}');
      print('Reminder type: ${selectedReminderType.value}');
      print('Reminder timer: ${selectedEventTime.value}');
      print('Reminder is repeat: ${isRepeat.value}');
      print('Reminder repeat type: ${selectedRepeatType.value}');
      print('Reminder Title: ${selectedEventDate.value}');
      print('Reminder notes: ${eventNotes.value}');

      isLoading.value = true;
      final deviceID = UserPreferencesUtils.getDeviceId;
      final requestModel = CreateReminderRequestModel(
        deviceId: deviceID,
        title: eventReminder.text,
        type: selectedReminderType.value,
        time: selectedEventTime.value,
        repeat: isReminderRepeat.value,
        daysOfWeek: selectedRepeatType.value,
        date: selectedEventDate.value,
        endDate: selectedEventDate.value,
        notes: eventNotes.text,
      );

      // API call using generic helper
      final responseModel = await THttpHelper.post<CreateEventResponseModel>(
        endpoint: ApiConstants.createReminder,
        requestData: requestModel.toJson(),
        fromJson: (json) => CreateEventResponseModel.fromJson(json),
      );

      CustomSnackBar.showSuccess(message: responseModel.message);
      eventReminder.clear();
      eventNotes.clear();

      selectedReminderType.value = '';
      selectedEventDate.value = '';
      selectedEventTime.value = '';
      selectedEventStartDate.value = '';
      selectedEventEndDate.value = '';
      selectedRepeatType.value = '';
      selectedAlertType.value = '';
      selectedRepeatRecurring.value = '';
      isReminderRepeat.value = false;

      Get.offAll(() => NavViews());
    } catch (e) {
      isLoading.value = false;
      CustomSnackBar.showError(message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getReminders() async {
    try {
      isLoadingReminders.value = true;

      final deviceID = UserPreferencesUtils.getDeviceId;
      final accessToken = UserPreferencesUtils.getAccessToken;

      // 🚨 Skip API if user is not logged in
      if (accessToken == null || accessToken.isEmpty) {
        reminders.clear();
        return;
      }

      final requestModel =
          GetEventRequestModel(deviceId: deviceID ?? 'unknown-device');

      // API call using generic helper
      final responseModel = await THttpHelper.post<GetReminderResponseModel>(
        endpoint: ApiConstants.getReminders,
        requestData: requestModel.toJson(),
        fromJson: (json) => GetReminderResponseModel.fromJson(json),
      );

      reminders.value = responseModel.data ?? [];
    } catch (e) {
      CustomSnackBar.showError(message: e.toString());
      reminders.clear();
    } finally {
      isLoadingReminders.value = false;
    }
  }

// Add this method to your EventController class

  Future<void> updateReminder({
    required String reminderId,
    required TextEditingController reminderTitle,
    required TextEditingController reminderNotes,
  }) async {
    try {
      isLoading.value = true;
      final deviceID = UserPreferencesUtils.getDeviceId;

      final requestModel = {
        "device_id": deviceID,
        "title": reminderTitle.text,
        "days_of_week": selectedRepeatType.value,
        "type": selectedEventType.value,
        "time": selectedEventTime.value,
        "end_date": selectedEventDate.value,
        "date": selectedEventDate.value,
        "repeat": isReminderRepeat.value,
        "notes": reminderNotes.text,
      };

      // API call using generic helper
      final responseModel = await THttpHelper.put<CreateEventResponseModel>(
        endpoint:
            '${ApiConstants.updateReminder}/$reminderId', // Add this constant
        requestData: requestModel,
        fromJson: (json) => CreateEventResponseModel.fromJson(json),
      );

      CustomSnackBar.showSuccess(message: responseModel.message);

      // Navigate back to main calendar screen with delay for better UX
      await Future.delayed(const Duration(milliseconds: 500));

      // Close any open dialogs first
      if (Get.isDialogOpen ?? false) {
        Get.back(); // Close confirmation dialog
      }

      Get.offAll(() => NavViews());
    } catch (e) {
      print("Edit Reminder Error: $e");
      isLoading.value = false;
      CustomSnackBar.showError(message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

// Also add deleteReminder method
  Future<void> deleteReminder({required String reminderId}) async {
    try {
      isLoading.value = true;
      final deviceId = UserPreferencesUtils.getDeviceId;

      final requestData = {
        "device_id": deviceId,
      };

      await THttpHelper.delete(
        endpoint:
            '${ApiConstants.deleteReminder}/$reminderId', // Add this constant
        requestData: requestData,
        fromJson: (json) => DeleteResponse.fromJson(json),
      );

      CustomSnackBar.showSuccess(message: 'Reminder deleted successfully');

      // Navigate back to main calendar screen with delay for better UX
      await Future.delayed(const Duration(milliseconds: 500));

      // Close any open dialogs first
      if (Get.isDialogOpen ?? false) {
        Get.back(); // Close confirmation dialog
      }

      Get.offAll(() => NavViews());
    } catch (e) {
      isLoading.value = false;
      CustomSnackBar.showError(message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }
}
