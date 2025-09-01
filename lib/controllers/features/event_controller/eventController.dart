import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:muslim_calendar/common/widgets/customSnackbar.dart';
import 'package:muslim_calendar/controllers/commonControllers/navController.dart';
import 'package:muslim_calendar/models/EventFormRequestModel.dart';
import 'package:muslim_calendar/utils/constants/colors.dart';

import '../../../models/custom_DropDownItemModel.dart';
import '../../../models/events/createEventRequestModel.dart';
import '../../../models/events/createEventResponseModel.dart';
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

  var selectedEventTime = ''.obs;
  var selectedEventDate = ''.obs;

  var selectedEventStartDate = 'Start Date'.obs;
  var selectedEventEndDate = 'End Date'.obs;

  var isRepeat = false.obs;
  var isAllDay = false.obs;
  var isReminderRepeat = true.obs;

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
      // Combine with current date
      final now = DateTime.now();
      final selectedDateTime = DateTime(
        now.year,
        now.month,
        now.day,
        picked.hour,
        picked.minute,
        now.second, // keep current seconds
        now.millisecond, // keep current ms
      );

      // Convert to UTC and format with ms + Z
      final formatted =
          DateFormat("HH:mm:ss.SSS'Z'").format(selectedDateTime.toUtc());

      selectedEventTime.value = formatted; // <-- saves "21:33:15.127Z"
    }
  }

  String formatTimeOfDay(TimeOfDay tod) {
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, tod.hour, tod.minute);
    return DateFormat.Hm().format(dt); // Or any other format you prefer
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

  Future<void> createEvent({
    required TextEditingController eventTitle,
    required TextEditingController eventLocation,
    required TextEditingController eventTag,
    required TextEditingController eventNotes,
  }) async {
    try {
      print('=== EVENT FORM VALUES ===');
      print('Event Title: ${eventTitle.text}');
      print('Event Location: ${eventLocation.text}');
      print('Event Type: ${selectedEventType.value}');
      print('Event Tag: ${eventTag.text}');
      print('Event Notes: ${eventNotes.text}');
      print('Repeat Type: ${selectedRepeatType.value}');
      print('Alert Type: ${selectedAlertType.value}');
      print('Repeat Recurring: ${selectedRepeatRecurring.value}');
      print('Is Remainder: ${isRemainder.value}');
      print('Event Time: ${selectedEventTime.value}');
      print('Event Date: ${selectedEventDate.value}');
      print('Start Date: ${selectedEventStartDate.value}');
      print('End Date: ${selectedEventEndDate.value}');
      print('Is Repeat: ${isRepeat.value}');
      print('Is All Day: ${isAllDay.value}');
      print('Is Reminder Repeat: ${isReminderRepeat.value}');
      print('Show Sign Up Banner: ${showSignUpBanner.value}');
      isLoading.value = true;
      final deviceID = UserPreferencesUtils.getDeviceId;
      final city = UserPreferencesUtils.city;
      final country = UserPreferencesUtils.country;
      final longitude = UserPreferencesUtils.longitude;
      final latitude = UserPreferencesUtils.latitude;
      final requestModel = CreateEventRequestModel(
        deviceId: deviceID,
        title: eventTitle.text,
        // make optional
        endTime: selectedEventTime.value,
        isAllDay: isAllDay.value,
        description: '',
        location: Location(
          id: 0,
          type: 'Point',
          coordinates: [
            longitude!,
            latitude!,
          ],
          name: city,
          city: city,
          country: country,
        ),
        daysOfWeek: selectedRepeatType.value,
        alert: selectedAlertType.value,
        tags: eventTag.text,
        eventType: selectedEventType.value,
        // make optional
        startTime: selectedEventTime.value,
        eventDate: selectedEventDate.value,
        eventTime: selectedEventTime.value,
        endRecurring: selectedRepeatRecurring.value,
        notes: eventNotes.text,
      );

      // API call using generic helper
      final responseModel = await THttpHelper.post<CreateEventResponseModel>(
        endpoint: ApiConstants.createEvent,
        requestData: requestModel.toJson(),
        fromJson: (json) => CreateEventResponseModel.fromJson(json),
      );

      CustomSnackBar.showSuccess(message: responseModel.message);

      final navController = NavController();
      navController.selectedIndex.value = 0;

      // Navigate if needed
      Get.back(); // go back after successful event creation
    } catch (e) {
      isLoading.value = false;
      CustomSnackBar.showError(message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }
}
