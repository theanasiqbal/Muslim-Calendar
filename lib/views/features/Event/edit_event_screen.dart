// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:intl/intl.dart';
// import 'package:muslim_calendar/common/widgets/TIconSvg.dart';
// import 'package:muslim_calendar/models/events/getEventResponseModel.dart';
// import 'package:muslim_calendar/models/events/getReminderResponseModel.dart';
// import 'package:muslim_calendar/utils/validators/validation.dart';
// import '../../../common/widgets/customDropDrown.dart';
// import '../../../common/widgets/custom_app_bar.dart';
// import '../../../common/widgets/onBoarding/customFormField.dart';
// import '../../../controllers/commonControllers/ActionButtonController.dart';
// import '../../../controllers/features/calenderController.dart';
// import '../../../controllers/features/event_controller/eventController.dart';
// import '../../../utils/constants/colors.dart';
// import '../../../utils/constants/sizes.dart';
// import '../../../utils/helpers/user_preference.dart';
// import '../../../utils/loaders/circular_loader.dart';
// import 'month_calendar_popup.dart';

// class EditEventScreen extends StatefulWidget {
//   final Datum? event;
//   final DatumForRemainders? reminder;
//   final bool isReminder;

//   const EditEventScreen({
//     super.key,
//     this.event,
//     this.reminder,
//     required this.isReminder,
//   });

//   @override
//   State<EditEventScreen> createState() => _EditEventScreenState();
// }

// class _EditEventScreenState extends State<EditEventScreen> {
//   final EventController _controller = Get.put(EventController());
//   final ValidationUtils _validationUtils = ValidationUtils();
//   final buttonController1 = Get.put(ActionButtonController(), tag: 'editBtn1');
//   final buttonController2 =
//       Get.put(ActionButtonController(), tag: 'deleteBtn2');

//   final HijriCalendarController hijriCalendarController =
//       Get.put(HijriCalendarController());

//   final TextEditingController _eventTitle = TextEditingController();
//   late final TextEditingController _eventLocation = TextEditingController();
//   final TextEditingController _eventTag = TextEditingController();
//   final TextEditingController _eventNotes = TextEditingController();

//   @override
//   void initState() {
//     super.initState();
//     _initializeFormData();
//   }

//   void _initializeFormData() {
//     if (widget.isReminder && widget.reminder != null) {
//       // Initialize for reminder
//       _eventTitle.text = widget.reminder!.title ?? '';
//       _eventLocation.text =
//           UserPreferencesUtils.city; // Reminders don't have location
//       _eventNotes.text = widget.reminder!.notes ?? '';

//       // Set controller values for reminder
//       _controller.selectedEventType.value = widget.reminder!.type ?? '';
//       _controller.selectedEventTime.value = widget.reminder!.time ?? '';
//       _controller.selectedEventDate.value = widget.reminder!.date != null
//           ? DateFormat('yyyy-MM-dd').format(widget.reminder!.date!)
//           : '';
//       _controller.isReminderRepeat.value = widget.reminder!.repeat ?? false;
//       _controller.selectedRepeatType.value = widget.reminder!.daysOfWeek ?? '';
//     } else if (!widget.isReminder && widget.event != null) {
//       // Initialize for event
//       _eventTitle.text = widget.event!.title ?? '';
//       _eventLocation.text =
//           widget.event!.location?.name ?? UserPreferencesUtils.city;
//       _eventNotes.text = widget.event!.notes ?? '';

//       // Set controller values for event
//       _controller.selectedEventType.value = widget.event!.eventType ?? '';
//       _controller.selectedEventTime.value = widget.event!.eventTime ?? '';
//       _controller.selectedEventDate.value = widget.event!.eventDate != null
//           ? DateFormat('yyyy-MM-dd').format(widget.event!.eventDate!)
//           : '';
//       _controller.isAllDay.value = widget.event!.isAllDay ?? false;
//       // _controller.selectedAlertType.value = widget.event!.alert ?? '';
//       // Add other event-specific fields as needed
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: CustomAppBar(
//         title: widget.isReminder ? "Edit Reminder" : "Edit Event",
//         showLeading: true,
//         showOtherIcons: false,
//         onLeadingTap: () => Get.back(),
//       ),
//       body: Form(
//         key: _controller.formKey,
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.all(16.0),
//           child: Obx(() {
//             return Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // Title
//                 Text(widget.isReminder ? "Reminder Title" : "Event Title"),
//                 const SizedBox(height: 6),
//                 CustomFormField(
//                   color: TColors.primary.withValues(alpha: .2),
//                   controller: _eventTitle,
//                   labelText: '',
//                   keyboardType: TextInputType.text,
//                   validator: (value) => _validationUtils.validateTitle(value,
//                       contextTitle: widget.isReminder ? "Reminder" : "Event"),
//                 ),
//                 const SizedBox(height: TSizes.spaceBtwInputFields),

//                 // Type
//                 Text(widget.isReminder ? "Reminder Type" : "Event Type"),
//                 const SizedBox(height: 6),
//                 CustomDropdownWithImage(
//                   color: TColors.white,
//                   selectedValue: _controller.selectedEventType,
//                   items: _controller.eventTypeOptions,
//                   hintText: 'Select Type',
//                   onChanged: (value) {
//                     if (value != null) {
//                       _controller.selectedEventType.value = value;
//                     }
//                   },
//                   validator: (value) {
//                     if (value == null || value.isEmpty) {
//                       return "Please select a ${widget.isReminder ? 'reminder' : 'event'} type";
//                     }
//                     return null;
//                   },
//                 ),
//                 const SizedBox(height: TSizes.spaceBtwInputFields),

//                 // Date and Time
//                 Row(
//                   children: [
//                     // Date
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(widget.isReminder
//                               ? "Reminder Date"
//                               : "Event Date"),
//                           const SizedBox(height: 6),
//                           FormField<String>(
//                             validator: (value) {
//                               if (_controller.selectedEventDate.value.isEmpty) {
//                                 return 'Please select a date';
//                               }
//                               return null;
//                             },
//                             builder: (FormFieldState<String> field) {
//                               return Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   GestureDetector(
//                                     onTap: () {
//                                       showDialog(
//                                         context: context,
//                                         builder: (context) =>
//                                             MonthCalendarPopup(
//                                           controller: hijriCalendarController,
//                                           initialMonth: DateTime.now(),
//                                           onDateSelected: (date) {
//                                             _controller
//                                                     .selectedEventDate.value =
//                                                 DateFormat('yyyy-MM-dd')
//                                                     .format(date);
//                                             field.didChange(_controller
//                                                 .selectedEventDate.value);
//                                           },
//                                         ),
//                                       );
//                                     },
//                                     child: Container(
//                                       height: 60,
//                                       width: double.infinity,
//                                       decoration: BoxDecoration(
//                                         color: TColors.primary
//                                             .withValues(alpha: .2),
//                                         borderRadius: BorderRadius.circular(10),
//                                         border: Border.all(
//                                           color: field.hasError
//                                               ? TColors.error
//                                               : TColors.primary,
//                                           width: 1.5,
//                                         ),
//                                       ),
//                                       child: Padding(
//                                         padding: const EdgeInsets.symmetric(
//                                             horizontal: 12, vertical: 20),
//                                         child: Row(
//                                           children: [
//                                             TIconSvg.buildSvgPicture(
//                                                 src:
//                                                     'assets/icons/solar-calendar.svg'),
//                                             const SizedBox(width: 8),
//                                             Text(
//                                               _controller.selectedEventDate
//                                                       .value.isEmpty
//                                                   ? "Select date"
//                                                   : _controller
//                                                       .selectedEventDate.value,
//                                             ),
//                                           ],
//                                         ),
//                                       ),
//                                     ),
//                                   ),
//                                   if (field.hasError)
//                                     Padding(
//                                       padding: const EdgeInsets.only(
//                                           left: 12, top: 5),
//                                       child: Text(
//                                         field.errorText!,
//                                         style: const TextStyle(
//                                             color: TColors.error, fontSize: 12),
//                                       ),
//                                     ),
//                                 ],
//                               );
//                             },
//                           ),
//                         ],
//                       ),
//                     ),
//                     const SizedBox(width: TSizes.spaceBtwInputFields),

//                     // Time
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(widget.isReminder
//                               ? "Reminder Time"
//                               : "Event Time"),
//                           const SizedBox(height: 6),
//                           FormField<String>(
//                             validator: (value) {
//                               if (_controller.selectedEventTime.value.isEmpty) {
//                                 return 'Please select a time';
//                               }
//                               return null;
//                             },
//                             builder: (FormFieldState<String> field) {
//                               return Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   GestureDetector(
//                                     onTap: () async {
//                                       await _controller.selectTime(context);
//                                       field.didChange(
//                                           _controller.selectedEventTime.value);
//                                     },
//                                     child: Container(
//                                       height: 60,
//                                       width: double.infinity,
//                                       decoration: BoxDecoration(
//                                         color: TColors.primary
//                                             .withValues(alpha: .2),
//                                         borderRadius: BorderRadius.circular(10),
//                                         border: Border.all(
//                                           color: field.hasError
//                                               ? TColors.error
//                                               : TColors.primary,
//                                           width: 1.5,
//                                         ),
//                                       ),
//                                       child: Padding(
//                                         padding: const EdgeInsets.symmetric(
//                                             horizontal: 12, vertical: 20),
//                                         child: Row(
//                                           children: [
//                                             const Icon(
//                                               Icons.access_time,
//                                               size: 20,
//                                               color: TColors.primary,
//                                             ),
//                                             const SizedBox(width: 8),
//                                             Text(
//                                               _controller.selectedEventTime
//                                                       .value.isEmpty
//                                                   ? "Select time"
//                                                   : _controller
//                                                       .selectedEventTime.value,
//                                             ),
//                                           ],
//                                         ),
//                                       ),
//                                     ),
//                                   ),
//                                   if (field.hasError)
//                                     Padding(
//                                       padding: const EdgeInsets.only(
//                                           left: 12, top: 5),
//                                       child: Text(
//                                         field.errorText!,
//                                         style: const TextStyle(
//                                             color: TColors.error, fontSize: 12),
//                                       ),
//                                     ),
//                                 ],
//                               );
//                             },
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: TSizes.spaceBtwInputFields),

//                 // Location (only for events)
//                 if (!widget.isReminder) ...[
//                   const Text("Event Location"),
//                   const SizedBox(height: 6),
//                   CustomFormField(
//                     controller: _eventLocation,
//                     labelText: 'Video Conference or Location',
//                     keyboardType: TextInputType.text,
//                     validator: _validationUtils.validateLocation,
//                   ),
//                   const SizedBox(height: TSizes.spaceBtwInputFields),

//                   // All Day toggle (only for events)
//                   Row(
//                     children: [
//                       const Text("All Day"),
//                       Transform.scale(
//                         scale: .5,
//                         alignment: Alignment.centerRight,
//                         child: CupertinoSwitch(
//                           value: _controller.isAllDay.value,
//                           onChanged: (newValue) {
//                             _controller.isAllDay.value = newValue;
//                           },
//                           activeTrackColor: TColors.primary,
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: TSizes.spaceBtwInputFields),

//                   // Alert (only for events)
//                   const Text("Alert"),
//                   const SizedBox(height: 6),
//                   CustomDropdownWithImage(
//                     color: TColors.white,
//                     selectedValue: _controller.selectedAlertType,
//                     items: _controller.alertTypeOptions,
//                     hintText: 'Select Alert Type',
//                     onChanged: (value) {
//                       if (value != null) {
//                         _controller.selectedAlertType.value = value;
//                       }
//                     },
//                   ),
//                   const SizedBox(height: TSizes.spaceBtwInputFields),
//                 ],

//                 // Repeat section
//                 Row(
//                   children: [
//                     const Text("Repeat"),
//                     Transform.scale(
//                       scale: .5,
//                       alignment: Alignment.centerRight,
//                       child: CupertinoSwitch(
//                         value: widget.isReminder
//                             ? _controller.isReminderRepeat.value
//                             : _controller.isRepeat.value,
//                         onChanged: (newValue) {
//                           if (widget.isReminder) {
//                             _controller.isReminderRepeat.value = newValue;
//                           } else {
//                             _controller.isRepeat.value = newValue;
//                           }
//                         },
//                         activeTrackColor: TColors.primary,
//                       ),
//                     ),
//                   ],
//                 ),

//                 // Repeat options
//                 if ((widget.isReminder && _controller.isReminderRepeat.value) ||
//                     (!widget.isReminder && _controller.isRepeat.value)) ...[
//                   const SizedBox(height: TSizes.spaceBtwInputFields),
//                   CustomDropdownWithImage(
//                     color: TColors.primary.withValues(alpha: .2),
//                     selectedValue: _controller.selectedRepeatType,
//                     items: _controller.repeatTypeOptions,
//                     hintText: 'Select Repeat Type',
//                     onChanged: (value) {
//                       if (value != null) {
//                         _controller.selectedRepeatType.value = value;
//                       }
//                     },
//                   ),
//                 ],
//                 const SizedBox(height: TSizes.spaceBtwInputFields),

//                 // Tag (only for events)
//                 if (!widget.isReminder) ...[
//                   const Text("Tag"),
//                   const SizedBox(height: 6),
//                   CustomFormField(
//                     color: TColors.primary.withValues(alpha: .2),
//                     controller: _eventTag,
//                     labelText: '',
//                     keyboardType: TextInputType.text,
//                     validator: _validationUtils.validateTag,
//                   ),
//                   const SizedBox(height: TSizes.spaceBtwInputFields),
//                 ],

//                 // Notes
//                 const Text("Notes"),
//                 const SizedBox(height: 6),
//                 CustomFormField(
//                   controller: _eventNotes,
//                   labelText: '',
//                   keyboardType: TextInputType.text,
//                   validator: _validationUtils.validateNotes,
//                   minLines: 3,
//                   maxLines: 20,
//                 ),
//                 const SizedBox(height: TSizes.spaceBtwInputFields * 2),

//                 // Update Button
//                 _controller.isLoading.value
//                     ? const Center(
//                         child: TCircularLoader(
//                           foregroundColor: TColors.primary,
//                           size: 34,
//                         ),
//                       )
//                     : SizedBox(
//                         width: double.infinity,
//                         child: ElevatedButton(
//                           onPressed: () async {
//                             if (_controller.formKey.currentState!.validate()) {
//                               if (widget.isReminder &&
//                                   widget.reminder != null) {
//                                 await _controller.updateReminder(
//                                   reminderId: widget.reminder!.id.toString(),
//                                   reminderTitle: _eventTitle,
//                                   reminderNotes: _eventNotes,
//                                 );
//                               } else if (widget.event != null) {
//                                 await _controller.updateEvent(
//                                   eventId: widget.event!.id.toString(),
//                                   eventTitle: _eventTitle,
//                                   eventLocation: _eventLocation,
//                                   eventTag: _eventTag,
//                                   eventNotes: _eventNotes,
//                                 );
//                               }
//                             }
//                           },
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: TColors.primary,
//                             foregroundColor: TColors.white,
//                             elevation: 0,
//                             side: BorderSide.none,
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(10),
//                             ),
//                             padding: const EdgeInsets.symmetric(vertical: 16),
//                           ),
//                           child: Text(
//                             widget.isReminder
//                                 ? 'Update Reminder'
//                                 : 'Update Event',
//                             style: const TextStyle(
//                               fontWeight: FontWeight.w600,
//                               fontSize: 16,
//                             ),
//                           ),
//                         ),
//                       ),
//               ],
//             );
//           }),
//         ),
//       ),
//     );
//   }

//   @override
//   void dispose() {
//     _eventTitle.dispose();
//     _eventLocation.dispose();
//     _eventNotes.dispose();
//     super.dispose();
//   }
// }

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:muslim_calendar/common/widgets/TIconSvg.dart';
import 'package:muslim_calendar/models/events/getEventResponseModel.dart';
import 'package:muslim_calendar/models/events/getReminderResponseModel.dart';
import 'package:muslim_calendar/utils/validators/validation.dart';
import '../../../common/widgets/customDropDrown.dart';
import '../../../common/widgets/custom_app_bar.dart';
import '../../../common/widgets/onBoarding/customFormField.dart';
import '../../../controllers/commonControllers/ActionButtonController.dart';
import '../../../controllers/features/calenderController.dart';
import '../../../controllers/features/event_controller/eventController.dart';
import '../../../utils/constants/colors.dart';
import '../../../utils/constants/sizes.dart';
import '../../../utils/helpers/user_preference.dart';
import '../../../utils/loaders/circular_loader.dart';
import 'month_calendar_popup.dart';

class EditEventScreen extends StatefulWidget {
  final Datum? event;
  final DatumForRemainders? reminder;
  final bool isReminder;

  const EditEventScreen({
    super.key,
    this.event,
    this.reminder,
    required this.isReminder,
  });

  @override
  State<EditEventScreen> createState() => _EditEventScreenState();
}

class _EditEventScreenState extends State<EditEventScreen> {
  final EventController _controller = Get.put(EventController());
  final ValidationUtils _validationUtils = ValidationUtils();
  final buttonController1 = Get.put(ActionButtonController(), tag: 'editBtn1');
  final buttonController2 =
      Get.put(ActionButtonController(), tag: 'deleteBtn2');

  final HijriCalendarController hijriCalendarController =
      Get.put(HijriCalendarController());

  final TextEditingController _eventTitle = TextEditingController();
  late final TextEditingController _eventLocation = TextEditingController();
  final TextEditingController _eventTag = TextEditingController();
  final TextEditingController _eventNotes = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initializeFormData();
  }

  void _initializeFormData() {
    if (widget.isReminder && widget.reminder != null) {
      // Initialize for reminder
      _eventTitle.text = widget.reminder!.title ?? '';
      _eventLocation.text =
          UserPreferencesUtils.city; // Reminders don't have location
      _eventNotes.text = widget.reminder!.notes ?? '';

      // Set controller values for reminder
      _controller.selectedEventType.value = widget.reminder!.type ?? '';
      _controller.selectedEventTime.value = widget.reminder!.time ?? '';
      _controller.selectedEventDate.value = widget.reminder!.date != null
          ? DateFormat('yyyy-MM-dd').format(widget.reminder!.date!)
          : '';
      _controller.isReminderRepeat.value = widget.reminder!.repeat ?? false;
      _controller.selectedRepeatType.value = widget.reminder!.daysOfWeek ?? '';
    } else if (!widget.isReminder && widget.event != null) {
      // Initialize for event
      _eventTitle.text = widget.event!.title ?? '';
      _eventLocation.text =
          widget.event!.location?.name ?? UserPreferencesUtils.city;
      _eventNotes.text = widget.event!.notes ?? '';

      // Set controller values for event
      _controller.selectedEventType.value = widget.event!.eventType ?? '';
      _controller.selectedEventTime.value = widget.event!.eventTime ?? '';
      _controller.selectedEventDate.value = widget.event!.eventDate != null
          ? DateFormat('yyyy-MM-dd').format(widget.event!.eventDate!)
          : '';
      _controller.isAllDay.value = widget.event!.isAllDay ?? false;
      // _controller.selectedAlertType.value = widget.event!.alert ?? '';
      // Add other event-specific fields as needed
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: widget.isReminder ? "Edit Reminder" : "Edit Event",
        showLeading: true,
        showOtherIcons: false,
        onLeadingTap: () => Get.back(),
      ),
      body: Column(
        children: [
          // Scrollable content
          Expanded(
            child: Form(
              key: _controller.formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Obx(() {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      Text(
                          widget.isReminder ? "Reminder Title" : "Event Title"),
                      const SizedBox(height: 6),
                      CustomFormField(
                        color: TColors.primary.withValues(alpha: .2),
                        controller: _eventTitle,
                        labelText: '',
                        keyboardType: TextInputType.text,
                        validator: (value) => _validationUtils.validateTitle(
                            value,
                            contextTitle:
                                widget.isReminder ? "Reminder" : "Event"),
                      ),
                      const SizedBox(height: TSizes.spaceBtwInputFields),

                      // Type
                      Text(widget.isReminder ? "Reminder Type" : "Event Type"),
                      const SizedBox(height: 6),
                      CustomDropdownWithImage(
                        color: TColors.white,
                        selectedValue: _controller.selectedEventType,
                        items: _controller.eventTypeOptions,
                        hintText: 'Select Type',
                        onChanged: (value) {
                          if (value != null) {
                            _controller.selectedEventType.value = value;
                          }
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Please select a ${widget.isReminder ? 'reminder' : 'event'} type";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: TSizes.spaceBtwInputFields),

                      // Date and Time
                      Row(
                        children: [
                          // Date
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(widget.isReminder
                                    ? "Reminder Date"
                                    : "Event Date"),
                                const SizedBox(height: 6),
                                FormField<String>(
                                  validator: (value) {
                                    if (_controller
                                        .selectedEventDate.value.isEmpty) {
                                      return 'Please select a date';
                                    }
                                    return null;
                                  },
                                  builder: (FormFieldState<String> field) {
                                    return Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        GestureDetector(
                                          onTap: () {
                                            showDialog(
                                              context: context,
                                              builder: (context) =>
                                                  MonthCalendarPopup(
                                                controller:
                                                    hijriCalendarController,
                                                initialMonth: DateTime.now(),
                                                onDateSelected: (date) {
                                                  _controller.selectedEventDate
                                                          .value =
                                                      DateFormat('yyyy-MM-dd')
                                                          .format(date);
                                                  field.didChange(_controller
                                                      .selectedEventDate.value);
                                                },
                                              ),
                                            );
                                          },
                                          child: Container(
                                            height: 60,
                                            width: double.infinity,
                                            decoration: BoxDecoration(
                                              color: TColors.primary
                                                  .withValues(alpha: .2),
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              border: Border.all(
                                                color: field.hasError
                                                    ? TColors.error
                                                    : TColors.primary,
                                                width: 1.5,
                                              ),
                                            ),
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 12,
                                                      vertical: 20),
                                              child: Row(
                                                children: [
                                                  TIconSvg.buildSvgPicture(
                                                      src:
                                                          'assets/icons/solar-calendar.svg'),
                                                  const SizedBox(width: 8),
                                                  Text(
                                                    _controller
                                                            .selectedEventDate
                                                            .value
                                                            .isEmpty
                                                        ? "Select date"
                                                        : _controller
                                                            .selectedEventDate
                                                            .value,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                        if (field.hasError)
                                          Padding(
                                            padding: const EdgeInsets.only(
                                                left: 12, top: 5),
                                            child: Text(
                                              field.errorText!,
                                              style: const TextStyle(
                                                  color: TColors.error,
                                                  fontSize: 12),
                                            ),
                                          ),
                                      ],
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: TSizes.spaceBtwInputFields),

                          // Time
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(widget.isReminder
                                    ? "Reminder Time"
                                    : "Event Time"),
                                const SizedBox(height: 6),
                                FormField<String>(
                                  validator: (value) {
                                    if (_controller
                                        .selectedEventTime.value.isEmpty) {
                                      return 'Please select a time';
                                    }
                                    return null;
                                  },
                                  builder: (FormFieldState<String> field) {
                                    return Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        GestureDetector(
                                          onTap: () async {
                                            await _controller
                                                .selectTime(context);
                                            field.didChange(_controller
                                                .selectedEventTime.value);
                                          },
                                          child: Container(
                                            height: 60,
                                            width: double.infinity,
                                            decoration: BoxDecoration(
                                              color: TColors.primary
                                                  .withValues(alpha: .2),
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              border: Border.all(
                                                color: field.hasError
                                                    ? TColors.error
                                                    : TColors.primary,
                                                width: 1.5,
                                              ),
                                            ),
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 12,
                                                      vertical: 20),
                                              child: Row(
                                                children: [
                                                  const Icon(
                                                    Icons.access_time,
                                                    size: 20,
                                                    color: TColors.primary,
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Text(
                                                    _controller
                                                            .selectedEventTime
                                                            .value
                                                            .isEmpty
                                                        ? "Select time"
                                                        : _controller
                                                            .selectedEventTime
                                                            .value,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                        if (field.hasError)
                                          Padding(
                                            padding: const EdgeInsets.only(
                                                left: 12, top: 5),
                                            child: Text(
                                              field.errorText!,
                                              style: const TextStyle(
                                                  color: TColors.error,
                                                  fontSize: 12),
                                            ),
                                          ),
                                      ],
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: TSizes.spaceBtwInputFields),

                      // Location (only for events)
                      if (!widget.isReminder) ...[
                        const Text("Event Location"),
                        const SizedBox(height: 6),
                        CustomFormField(
                          controller: _eventLocation,
                          labelText: 'Video Conference or Location',
                          keyboardType: TextInputType.text,
                          validator: _validationUtils.validateLocation,
                        ),
                        const SizedBox(height: TSizes.spaceBtwInputFields),

                        // All Day toggle (only for events)
                        Row(
                          children: [
                            const Text("All Day"),
                            Transform.scale(
                              scale: .5,
                              alignment: Alignment.centerRight,
                              child: CupertinoSwitch(
                                value: _controller.isAllDay.value,
                                onChanged: (newValue) {
                                  _controller.isAllDay.value = newValue;
                                },
                                activeTrackColor: TColors.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: TSizes.spaceBtwInputFields),

                        // Alert (only for events)
                        const Text("Alert"),
                        const SizedBox(height: 6),
                        CustomDropdownWithImage(
                          color: TColors.white,
                          selectedValue: _controller.selectedAlertType,
                          items: _controller.alertTypeOptions,
                          hintText: 'Select Alert Type',
                          onChanged: (value) {
                            if (value != null) {
                              _controller.selectedAlertType.value = value;
                            }
                          },
                        ),
                        const SizedBox(height: TSizes.spaceBtwInputFields),
                      ],

                      // Repeat section
                      Row(
                        children: [
                          const Text("Repeat"),
                          Transform.scale(
                            scale: .5,
                            alignment: Alignment.centerRight,
                            child: CupertinoSwitch(
                              value: widget.isReminder
                                  ? _controller.isReminderRepeat.value
                                  : _controller.isRepeat.value,
                              onChanged: (newValue) {
                                if (widget.isReminder) {
                                  _controller.isReminderRepeat.value = newValue;
                                } else {
                                  _controller.isRepeat.value = newValue;
                                }
                              },
                              activeTrackColor: TColors.primary,
                            ),
                          ),
                        ],
                      ),

                      // Repeat options
                      if ((widget.isReminder &&
                              _controller.isReminderRepeat.value) ||
                          (!widget.isReminder &&
                              _controller.isRepeat.value)) ...[
                        const SizedBox(height: TSizes.spaceBtwInputFields),
                        CustomDropdownWithImage(
                          color: TColors.primary.withValues(alpha: .2),
                          selectedValue: _controller.selectedRepeatType,
                          items: _controller.repeatTypeOptions,
                          hintText: 'Select Repeat Type',
                          onChanged: (value) {
                            if (value != null) {
                              _controller.selectedRepeatType.value = value;
                            }
                          },
                        ),
                      ],
                      const SizedBox(height: TSizes.spaceBtwInputFields),

                      // Tag (only for events)
                      if (!widget.isReminder) ...[
                        const Text("Tag"),
                        const SizedBox(height: 6),
                        CustomFormField(
                          color: TColors.primary.withValues(alpha: .2),
                          controller: _eventTag,
                          labelText: '',
                          keyboardType: TextInputType.text,
                          validator: _validationUtils.validateTag,
                        ),
                        const SizedBox(height: TSizes.spaceBtwInputFields),
                      ],

                      // Notes
                      const Text("Notes"),
                      const SizedBox(height: 6),
                      CustomFormField(
                        controller: _eventNotes,
                        labelText: '',
                        keyboardType: TextInputType.text,
                        validator: _validationUtils.validateNotes,
                        minLines: 3,
                        maxLines: 20,
                      ),
                      // Add extra space at the bottom to prevent content being hidden behind the button
                      const SizedBox(height: 100),
                    ],
                  );
                }),
              ),
            ),
          ),

          // Fixed bottom button
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: Obx(() => _controller.isLoading.value
                  ? const Center(
                      child: TCircularLoader(
                        foregroundColor: TColors.primary,
                        size: 34,
                      ),
                    )
                  : ElevatedButton(
                      onPressed: () async {
                        if (_controller.formKey.currentState!.validate()) {
                          if (widget.isReminder && widget.reminder != null) {
                            await _controller.updateReminder(
                              reminderId: widget.reminder!.id.toString(),
                              reminderTitle: _eventTitle,
                              reminderNotes: _eventNotes,
                            );
                          } else if (widget.event != null) {
                            await _controller.updateEvent(
                              eventId: widget.event!.id.toString(),
                              eventTitle: _eventTitle,
                              eventLocation: _eventLocation,
                              eventTag: _eventTag,
                              eventNotes: _eventNotes,
                            );
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: TColors.primary,
                        foregroundColor: TColors.white,
                        elevation: 0,
                        side: BorderSide.none,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text(
                        widget.isReminder ? 'Update Reminder' : 'Update Event',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                    )),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _eventTitle.dispose();
    _eventLocation.dispose();
    _eventNotes.dispose();
    super.dispose();
  }
}
