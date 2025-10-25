import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:muslim_calendar/common/widgets/TIconSvg.dart';
import 'package:muslim_calendar/utils/validators/validation.dart';
import '../../../../common/widgets/customDropDrown.dart';
import '../../../../common/widgets/onBoarding/customFormField.dart';
import '../../../../controllers/features/calenderController.dart';
import '../../../../controllers/features/event_controller/eventController.dart';
import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/sizes.dart';
import '../../../../utils/helpers/user_preference.dart';
import 'month_calendar_popup.dart';

class EventForm extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final EventController controller;
  final RxBool submitted;
  final TextEditingController eventTitle;
  final TextEditingController eventLocation;
  final TextEditingController eventTag;
  final TextEditingController eventNotes;
  final TextEditingController eventTypeController;

  const EventForm({
    super.key,
    required this.formKey,
    required this.controller,
    required this.submitted,
    required this.eventTitle,
    required this.eventLocation,
    required this.eventTag,
    required this.eventNotes,
    required this.eventTypeController,
  });

  @override
  State<EventForm> createState() => _EventFormState();
}

class _EventFormState extends State<EventForm> {
  final ValidationUtils _validationUtils = ValidationUtils();
  final HijriCalendarController calendarController =
      Get.put(HijriCalendarController());

  // Form field keys
  final GlobalKey<FormFieldState> _eventTitleFormFieldKey =
      GlobalKey<FormFieldState>();
  final GlobalKey<FormFieldState> _eventTypeFormFieldKey =
      GlobalKey<FormFieldState>();

  @override
  void initState() {
    super.initState();
    widget.eventLocation.text = UserPreferencesUtils.city;
    _setupValidationListeners();
  }

  void _setupValidationListeners() {
    widget.eventTitle.addListener(_clearTitleValidation);
    widget.eventLocation.addListener(_clearLocationValidation);
    widget.eventTag.addListener(_clearTagValidation);
    widget.eventTypeController.addListener(_clearEventTypeValidation);

    // Listen to reactive validation updates
    widget.controller.selectedEventDate.listen((_) => _triggerFormValidation());
    widget.controller.selectedEventTime.listen((_) => _triggerFormValidation());
    widget.controller.selectedEventRecurringEndDate
        .listen((_) => _triggerFormValidation());
    widget.controller.selectedEventStartDate
        .listen((_) => _triggerFormValidation());
    widget.controller.selectedEventEndDate
        .listen((_) => _triggerFormValidation());
    widget.controller.selectedAlertType.listen((_) => _triggerFormValidation());
    widget.controller.selectedRepeatType
        .listen((_) => _triggerFormValidation());
    widget.controller.isRepeat.listen((_) => _triggerFormValidation());
    widget.controller.isAllDay.listen((_) => _triggerFormValidation());
  }

  void _triggerFormValidation() {
    if (widget.submitted.value) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (widget.formKey.currentState?.mounted ?? false) {
          widget.formKey.currentState?.validate();
        }
      });
    }
  }

  void _clearTitleValidation() {
    if (widget.eventTitle.text.isNotEmpty && widget.submitted.value) {
      _eventTitleFormFieldKey.currentState?.validate();
    }
  }

  void _clearLocationValidation() {
    if (widget.eventLocation.text.isNotEmpty && widget.submitted.value) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (widget.formKey.currentState?.mounted ?? false) {
          widget.formKey.currentState?.validate();
        }
      });
    }
  }

  void _clearTagValidation() {
    if (widget.eventTag.text.isNotEmpty && widget.submitted.value) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (widget.formKey.currentState?.mounted ?? false) {
          widget.formKey.currentState?.validate();
        }
      });
    }
  }

  void _clearEventTypeValidation() {
    if (widget.eventTypeController.text.isNotEmpty && widget.submitted.value) {
      _eventTypeFormFieldKey.currentState?.validate();
    }
  }

  // Validation methods
  String? _validateTitle(String? value) {
    if (!widget.submitted.value) return null;
    if (value == null || value.isEmpty) {
      return "pleaseEnterEventTitle".tr;
    }
    return null;
  }

  String? _validateType(String? value) {
    if (!widget.submitted.value) return null;
    if (value == null || value.isEmpty) {
      return "pleaseSelectEventType".tr;
    }
    return null;
  }

  String? _validateLocation(String? value) {
    if (!widget.submitted.value) return null;
    if (value == null || value.isEmpty) {
      return "pleaseEnterLocation".tr;
    }
    return null;
  }

  String? _validateTag(String? value) {
    if (!widget.submitted.value) return null;
    if (value == null || value.isEmpty) {
      return "pleaseEnterTag".tr;
    }
    return null;
  }

  String? _validateDate(String? value) {
    if (!widget.submitted.value) return null;
    if (value == null || value.isEmpty) {
      return "pleaseSelectDate".tr;
    }
    return null;
  }

  String? _validateTime(String? value) {
    if (!widget.submitted.value) return null;
    if (value == null || value.isEmpty) {
      return "pleaseSelectTime".tr;
    }
    return null;
  }

  String? _validateRecurringEndDate(String? value) {
    if (!widget.submitted.value) return null;
    if (widget.controller.isRepeat.value && (value == null || value.isEmpty)) {
      return "pleaseSelectRecurringEndDate".tr;
    }
    return null;
  }

  String? _validateAlert(String? value) {
    if (!widget.submitted.value) return null;
    if (value == null || value.isEmpty) {
      return "pleaseSelectAlert".tr;
    }
    return null;
  }

  String? _validateStartDate(String? value) {
    if (!widget.submitted.value) return null;
    if (widget.controller.isAllDay.value && (value == null || value.isEmpty)) {
      return "pleaseSelectStartDate".tr;
    }
    return null;
  }

  String? _validateEndDate(String? value) {
    if (!widget.submitted.value) return null;
    if (widget.controller.isAllDay.value && (value == null || value.isEmpty)) {
      return "pleaseSelectEndDate".tr;
    }
    return null;
  }

  String? _validateRepeatType(String? value) {
    if (!widget.submitted.value) return null;
    if (widget.controller.isRepeat.value && (value == null || value.isEmpty)) {
      return "selectRepeatType".tr;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: widget.formKey,
      autovalidateMode: widget.submitted.value
          ? AutovalidateMode.onUserInteraction
          : AutovalidateMode.disabled,
      child: Obx(() {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Event Title
            Text("eventTitle".tr),
            const SizedBox(height: 6),
            CustomFormField(
              key: _eventTitleFormFieldKey,
              color: TColors.primary.withValues(alpha: .2),
              controller: widget.eventTitle,
              labelText: '',
              keyboardType: TextInputType.text,
              validator: _validateTitle,
            ),
            const SizedBox(height: TSizes.spaceBtwInputFields),

            // Event Type
            Text("eventType".tr),
            const SizedBox(height: 6),
            CustomDropdownWithImage(
              key: _eventTypeFormFieldKey,
              color: TColors.white,
              selectedValue: widget.controller.selectedEventType,
              items: widget.controller.eventTypeOptions,
              hintText: "tSelect".tr,
              onChanged: (value) {
                if (value != null) {
                  widget.controller.selectedEventType.value = value;
                  widget.eventTypeController.text = value;
                  _clearEventTypeValidation();
                }
              },
              validator: _validateType,
            ),
            const SizedBox(height: TSizes.spaceBtwInputFields),

            // Event Date and Time Row
            Row(
              children: [
                // Event Date
                Expanded(
                  child: Column(
                    spacing: 6,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("eventDate".tr),
                      FormField<String>(
                        validator: _validateDate,
                        builder: (FormFieldState<String> field) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              GestureDetector(
                                onTap: () {
                                  showDialog(
                                    context: context,
                                    builder: (context) => MonthCalendarPopup(
                                      controller: calendarController,
                                      initialMonth: DateTime.now(),
                                      onDateSelected: (date) {
                                        widget.controller.selectedEventDate
                                                .value =
                                            DateFormat('yyyy-MM-dd')
                                                .format(date);
                                        field.didChange(widget.controller
                                            .selectedEventDate.value);
                                      },
                                    ),
                                  );
                                },
                                child: Container(
                                  height: 60,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color:
                                        TColors.primary.withValues(alpha: .2),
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
                                      spacing: 8,
                                      children: [
                                        TIconSvg.buildSvgPicture(
                                            src:
                                                'assets/icons/solar-calendar.svg'),
                                        Text(
                                          widget.controller.selectedEventDate
                                                  .value.isEmpty
                                              ? "selectDate".tr
                                              : widget.controller
                                                  .selectedEventDate.value,
                                          style: TextStyle(
                                            color: widget
                                                    .controller
                                                    .selectedEventDate
                                                    .value
                                                    .isEmpty
                                                ? TColors.textHintColor
                                                : null,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              if (field.hasError)
                                Padding(
                                  padding:
                                      const EdgeInsets.only(left: 12, top: 5),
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
                    spacing: 6,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("eventTime".tr),
                      FormField<String>(
                        validator: _validateTime,
                        builder: (FormFieldState<String> field) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              GestureDetector(
                                onTap: () async {
                                  await widget.controller.selectTime(context);
                                  field.didChange(widget
                                      .controller.selectedEventTime.value);
                                },
                                child: Container(
                                  height: 60,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color:
                                        TColors.primary.withValues(alpha: .2),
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
                                        const Icon(
                                          Icons.access_time,
                                          size: 19,
                                          color: TColors.primary,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          widget.controller.displayEventTime
                                                  .value.isEmpty
                                              ? "selectTime".tr
                                              : widget.controller
                                                  .displayEventTime.value,
                                          style: TextStyle(
                                            color: widget
                                                    .controller
                                                    .displayEventTime
                                                    .value
                                                    .isEmpty
                                                ? TColors.textHintColor
                                                : null,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              if (field.hasError)
                                Padding(
                                  padding:
                                      const EdgeInsets.only(left: 12, top: 5),
                                  child: Text(
                                    field.errorText!,
                                    style: const TextStyle(
                                      color: TColors.error,
                                      fontSize: 12,
                                    ),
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
            Text("eventLocation".tr),
            const SizedBox(height: 5),
            CustomFormField(
              color: TColors.primary.withValues(alpha: .2),
              controller: widget.eventLocation,
              labelText: "eventLocationHint".tr,
              keyboardType: TextInputType.text,
              validator: _validateLocation,
            ),
            const SizedBox(height: TSizes.spaceBtwInputFields),

            // Repeat and All Day Switches
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  spacing: 10,
                  children: [
                    Text("repeat".tr),
                    Transform.scale(
                      scale: .5,
                      alignment: Alignment.centerRight,
                      child: CupertinoSwitch(
                        value: widget.controller.isRepeat.value,
                        onChanged: (newValue) {
                          widget.controller.isRepeat.value = newValue;
                        },
                        activeTrackColor: TColors.primary,
                      ),
                    ),
                  ],
                ),
                Row(
                  spacing: 10,
                  children: [
                    Text("allDay".tr),
                    Transform.scale(
                      scale: .5,
                      alignment: Alignment.centerRight,
                      child: CupertinoSwitch(
                        value: widget.controller.isAllDay.value,
                        onChanged: (newValue) {
                          widget.controller.isAllDay.value = newValue;
                        },
                        activeTrackColor: TColors.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            // Repeat and All Day Fields Row
            Row(
              children: [
                // Repeat Type and Recurring End Date
                widget.controller.isRepeat.value
                    ? Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomDropdownWithImage(
                              color: TColors.primary.withValues(alpha: .2),
                              selectedValue:
                                  widget.controller.selectedRepeatType,
                              items: widget.controller.repeatTypeOptions,
                              hintText: 'tSelect'.tr,
                              onChanged: (value) {
                                if (value != null) {
                                  widget.controller.selectedRepeatType.value =
                                      value;
                                }
                              },
                              validator: _validateRepeatType,
                            ),
                            const SizedBox(height: 10),
                            FormField<String>(
                              validator: _validateRecurringEndDate,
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
                                            controller: calendarController,
                                            initialMonth: DateTime.now(),
                                            onDateSelected: (date) {
                                              widget
                                                  .controller
                                                  .selectedEventRecurringEndDate
                                                  .value = DateFormat(
                                                      'yyyy-MM-dd')
                                                  .format(date);
                                              field.didChange(widget
                                                  .controller
                                                  .selectedEventRecurringEndDate
                                                  .value);
                                            },
                                          ),
                                        );
                                      },
                                      child: Container(
                                        height: 57,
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
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 12),
                                          child: Row(
                                            spacing: 8,
                                            children: [
                                              TIconSvg.buildSvgPicture(
                                                height: 17,
                                                src:
                                                    'assets/icons/solar-calendar.svg',
                                              ),
                                              Text(
                                                widget
                                                        .controller
                                                        .selectedEventRecurringEndDate
                                                        .value
                                                        .isEmpty
                                                    ? "endRecurring".tr
                                                    : widget
                                                        .controller
                                                        .selectedEventRecurringEndDate
                                                        .value,
                                                style: TextStyle(
                                                  color: widget
                                                          .controller
                                                          .selectedEventRecurringEndDate
                                                          .value
                                                          .isEmpty
                                                      ? TColors.textHintColor
                                                      : null,
                                                  fontWeight: FontWeight.w400,
                                                  fontFamily: 'PublicSans',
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
                                            left: 12, top: 4),
                                        child: Text(
                                          field.errorText ?? '',
                                          style: const TextStyle(
                                            color: Colors.red,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      )
                    : const Expanded(child: SizedBox.shrink()),
                const SizedBox(width: TSizes.spaceBtwInputFields),

                // Start Date and End Date
                widget.controller.isAllDay.value
                    ? Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            // Start Date
                            FormField<String>(
                              validator: _validateStartDate,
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
                                            controller: calendarController,
                                            initialMonth: DateTime.now(),
                                            onDateSelected: (date) {
                                              widget
                                                      .controller
                                                      .selectedEventStartDate
                                                      .value =
                                                  DateFormat('yyyy-MM-dd')
                                                      .format(date);
                                              field.didChange(widget
                                                  .controller
                                                  .selectedEventStartDate
                                                  .value);
                                            },
                                          ),
                                        );
                                      },
                                      child: Container(
                                        height: 57,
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
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 12),
                                          child: Row(
                                            spacing: 8,
                                            children: [
                                              TIconSvg.buildSvgPicture(
                                                height: 17,
                                                src:
                                                    'assets/icons/solar-calendar.svg',
                                              ),
                                              Text(
                                                widget
                                                        .controller
                                                        .selectedEventStartDate
                                                        .value
                                                        .isEmpty
                                                    ? "startDate".tr
                                                    : widget
                                                        .controller
                                                        .selectedEventStartDate
                                                        .value,
                                                style: const TextStyle(
                                                  color: TColors.textHintColor,
                                                  fontWeight: FontWeight.w400,
                                                  fontFamily: 'PublicSans',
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
                                            left: 12, top: 4),
                                        child: Text(
                                          field.errorText ?? '',
                                          style: const TextStyle(
                                            color: Colors.red,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                  ],
                                );
                              },
                            ),
                            const SizedBox(height: 10),

                            // End Date
                            FormField<String>(
                              validator: _validateEndDate,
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
                                            controller: calendarController,
                                            initialMonth: DateTime.now(),
                                            onDateSelected: (date) {
                                              widget
                                                      .controller
                                                      .selectedEventEndDate
                                                      .value =
                                                  DateFormat('yyyy-MM-dd')
                                                      .format(date);
                                              field.didChange(widget.controller
                                                  .selectedEventEndDate.value);
                                            },
                                          ),
                                        );
                                      },
                                      child: Container(
                                        height: 57,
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
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 12),
                                          child: Row(
                                            spacing: 8,
                                            children: [
                                              TIconSvg.buildSvgPicture(
                                                height: 17,
                                                src:
                                                    'assets/icons/solar-calendar.svg',
                                              ),
                                              Text(
                                                widget
                                                        .controller
                                                        .selectedEventEndDate
                                                        .value
                                                        .isEmpty
                                                    ? "endDate".tr
                                                    : widget
                                                        .controller
                                                        .selectedEventEndDate
                                                        .value,
                                                style: const TextStyle(
                                                  color: TColors.textHintColor,
                                                  fontWeight: FontWeight.w400,
                                                  fontFamily: 'PublicSans',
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
                                            left: 12, top: 4),
                                        child: Text(
                                          field.errorText ?? '',
                                          style: const TextStyle(
                                            color: Colors.red,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      )
                    : const Expanded(child: SizedBox.shrink()),
              ],
            ),
            const SizedBox(height: TSizes.spaceBtwInputFields),

            // Alert
            Text("alert".tr),
            const SizedBox(height: 5),
            CustomDropdownWithImage(
              color: TColors.white,
              selectedValue: widget.controller.selectedAlertType,
              items: widget.controller.alertTypeOptions,
              hintText: 'tSelect'.tr,
              onChanged: (value) {
                if (value != null) {
                  widget.controller.selectedAlertType.value = value;
                }
              },
              validator: _validateAlert,
            ),
            const SizedBox(height: TSizes.spaceBtwInputFields),

            // Tag
            Text("tag".tr),
            const SizedBox(height: 6),
            CustomFormField(
              color: TColors.primary.withValues(alpha: .2),
              controller: widget.eventTag,
              labelText: '',
              keyboardType: TextInputType.text,
              validator: _validateTag,
            ),
            const SizedBox(height: TSizes.spaceBtwInputFields),

            // Notes
            Text("notes".tr),
            const SizedBox(height: 6),
            CustomFormField(
              color: TColors.primary.withValues(alpha: .2),
              controller: widget.eventNotes,
              labelText: '',
              keyboardType: TextInputType.text,
              validator: _validationUtils.validateNotes,
              minLines: 3,
              maxLines: 20,
            ),
          ],
        );
      }),
    );
  }
}
