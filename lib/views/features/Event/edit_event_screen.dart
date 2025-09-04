import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:muslim_calendar/common/widgets/TIconSvg.dart';
import 'package:muslim_calendar/models/events/getEventResponseModel.dart';
import 'package:muslim_calendar/utils/validators/validation.dart';
import '../../../common/widgets/ActionButtonWidget.dart';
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
  final Datum event;

  const EditEventScreen({super.key, required this.event});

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
    // Populate text controllers
    _eventTitle.text = widget.event.title ?? '';
    _eventLocation.text =
        widget.event.location?.name ?? UserPreferencesUtils.city;
    // _eventTag.text = widget.event.tags ?? '';
    _eventNotes.text = widget.event.notes ?? '';
  }

  void _showDeleteConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: TColors.white,
        title: const Text(
          'Delete Event',
          style: TextStyle(
            fontFamily: 'PublicSans',
            fontWeight: FontWeight.w600,
            color: TColors.textSecondary,
          ),
        ),
        content: const Text(
          'Are you sure you want to delete this event? This action cannot be undone.',
          style: TextStyle(
            fontFamily: 'PublicSans',
            color: TColors.darkerGrey,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text(
              'Cancel',
              style: TextStyle(color: TColors.darkerGrey),
            ),
          ),
          TextButton(
            onPressed: () async {
              Get.back(); // Close dialog first
              await _controller.deleteEvent(
                  eventId: widget.event.id.toString());
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: "Edit Event",
        showLeading: true,
        showOtherIcons: false,
        onLeadingTap: () => Get.back(),
      ),
      body: Form(
        key: _controller.formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Obx(() {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Event Title
                const Text("Event Title"),
                const SizedBox(height: 6),
                CustomFormField(
                  color: TColors.primary.withValues(alpha: .2),
                  controller: _eventTitle,
                  labelText: '',
                  keyboardType: TextInputType.text,
                  validator: (value) => _validationUtils.validateTitle(value,
                      contextTitle: "Event"),
                ),
                const SizedBox(height: TSizes.spaceBtwInputFields),

                // Event Type
                const Text("Event Type"),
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
                      return "Please select an event type";
                    }
                    return null;
                  },
                ),
                const SizedBox(height: TSizes.spaceBtwInputFields),

                // Event Date and Time
                Row(
                  children: [
                    // Event Date
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Event Date"),
                          const SizedBox(height: 6),
                          FormField<String>(
                            validator: (value) {
                              if (_controller.selectedEventDate.value.isEmpty) {
                                return 'Please select a date';
                              }
                              return null;
                            },
                            builder: (FormFieldState<String> field) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  GestureDetector(
                                    onTap: () {
                                      showDialog(
                                        context: context,
                                        builder: (context) =>
                                            MonthCalendarPopup(
                                          controller: hijriCalendarController,
                                          initialMonth: DateTime.now(),
                                          onDateSelected: (date) {
                                            _controller
                                                    .selectedEventDate.value =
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
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: field.hasError
                                              ? TColors.error
                                              : TColors.primary,
                                          width: 1.5,
                                        ),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12, vertical: 20),
                                        child: Row(
                                          children: [
                                            TIconSvg.buildSvgPicture(
                                                src:
                                                    'assets/icons/solar-calendar.svg'),
                                            const SizedBox(width: 8),
                                            Text(
                                              _controller.selectedEventDate
                                                      .value.isEmpty
                                                  ? "Select date"
                                                  : _controller
                                                      .selectedEventDate.value,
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
                                            color: TColors.error, fontSize: 12),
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

                    // Event Time
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Event Time"),
                          const SizedBox(height: 6),
                          FormField<String>(
                            validator: (value) {
                              if (_controller.selectedEventTime.value.isEmpty &&
                                  !_controller.isAllDay.value) {
                                return 'Please select a time';
                              }
                              return null;
                            },
                            builder: (FormFieldState<String> field) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  GestureDetector(
                                    onTap: _controller.isAllDay.value
                                        ? null
                                        : () async {
                                            await _controller
                                                .selectTime(context);
                                            field.didChange(_controller
                                                .selectedEventTime.value);
                                          },
                                    child: Container(
                                      height: 60,
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        color: _controller.isAllDay.value
                                            ? TColors.primary
                                                .withValues(alpha: .1)
                                            : TColors.primary
                                                .withValues(alpha: .2),
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: field.hasError
                                              ? TColors.error
                                              : TColors.primary,
                                          width: 1.5,
                                        ),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12, vertical: 20),
                                        child: Row(
                                          children: [
                                            Icon(
                                              Icons.access_time,
                                              size: 20,
                                              color: _controller.isAllDay.value
                                                  ? TColors.darkerGrey
                                                  : TColors.primary,
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              _controller.isAllDay.value
                                                  ? "All Day"
                                                  : (_controller
                                                          .selectedEventTime
                                                          .value
                                                          .isEmpty
                                                      ? "Select time"
                                                      : _controller
                                                          .selectedEventTime
                                                          .value),
                                              style: TextStyle(
                                                color:
                                                    _controller.isAllDay.value
                                                        ? TColors.darkerGrey
                                                        : TColors.textPrimary,
                                              ),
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
                                            color: TColors.error, fontSize: 12),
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

                // Event Location
                const Text("Event Location"),
                const SizedBox(height: 6),
                CustomFormField(
                  controller: _eventLocation,
                  labelText: 'Video Conference or Location',
                  keyboardType: TextInputType.text,
                  validator: _validationUtils.validateLocation,
                ),
                const SizedBox(height: TSizes.spaceBtwInputFields),

                // All Day and Repeat toggles
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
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
                    Row(
                      children: [
                        const Text("Repeat"),
                        Transform.scale(
                          scale: .5,
                          alignment: Alignment.centerRight,
                          child: CupertinoSwitch(
                            value: _controller.isRepeat.value,
                            onChanged: (newValue) {
                              _controller.isRepeat.value = newValue;
                            },
                            activeTrackColor: TColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                // Repeat options (show only if repeat is enabled)
                if (_controller.isRepeat.value) ...[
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

                // Alert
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

                // Tag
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
                const SizedBox(height: TSizes.spaceBtwInputFields * 2),

                // Update and Delete Buttons
                _controller.isLoading.value
                    ? const Center(
                        child: TCircularLoader(
                          foregroundColor: TColors.primary,
                          size: 34,
                        ),
                      )
                    : Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () async {
                                if (_controller.formKey.currentState!
                                    .validate()) {
                                  await _controller.updateEvent(
                                    eventId: widget.event.id.toString(),
                                    eventTitle: _eventTitle,
                                    eventLocation: _eventLocation,
                                    eventTag: _eventTag,
                                    eventNotes: _eventNotes,
                                  );
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: TColors.primary,
                                foregroundColor: TColors.white,
                                elevation: 0,
                                side:
                                    BorderSide.none, // This removes any border
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16),
                              ),
                              child: const Text(
                                'Update Event',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: TSizes.spaceBtwInputFields),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () async {
                                _showDeleteConfirmation();
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: TColors.error,
                                foregroundColor: TColors.white,
                                elevation: 0,
                                side:
                                    BorderSide.none, // This removes the border
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16),
                              ),
                              child: const Text(
                                'Delete Event',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                const SizedBox(height: TSizes.spaceBtwInputFields),
              ],
            );
          }),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _eventTitle.dispose();
    _eventLocation.dispose();
    _eventNotes.dispose();
    // It's not necessary to dispose GetX controllers
    // Get.delete<EventController>();
    super.dispose();
  }
}
