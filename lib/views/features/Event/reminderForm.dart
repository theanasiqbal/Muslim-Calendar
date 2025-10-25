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
import 'month_calendar_popup.dart';

class ReminderForm extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final EventController controller;
  final RxBool submitted;
  final TextEditingController reminderTitle;
  final TextEditingController reminderNotes;
  final TextEditingController reminderTypeController;

  const ReminderForm({
    super.key,
    required this.formKey,
    required this.controller,
    required this.submitted,
    required this.reminderTitle,
    required this.reminderNotes,
    required this.reminderTypeController,
  });

  @override
  State<ReminderForm> createState() => _ReminderFormState();
}

class _ReminderFormState extends State<ReminderForm> {
  final ValidationUtils _validationUtils = ValidationUtils();
  final HijriCalendarController calendarController =
      Get.put(HijriCalendarController());

  // Form field keys
  final GlobalKey<FormFieldState> _reminderTitleFormFieldKey =
      GlobalKey<FormFieldState>();
  final GlobalKey<FormFieldState> _reminderTypeFormFieldKey =
      GlobalKey<FormFieldState>();

  @override
  void initState() {
    super.initState();
    _setupValidationListeners();
  }

  void _setupValidationListeners() {
    widget.reminderTitle.addListener(_clearTitleValidation);
    widget.reminderTypeController.addListener(_clearReminderTypeValidation);

    // Listen to reactive validation updates
    widget.controller.selectedEventDate.listen((_) => _triggerFormValidation());
    widget.controller.selectedEventTime.listen((_) => _triggerFormValidation());
    widget.controller.selectedReminderEndDate
        .listen((_) => _triggerFormValidation());
    widget.controller.selectedRepeatType
        .listen((_) => _triggerFormValidation());
    widget.controller.isReminderRepeat.listen((_) => _triggerFormValidation());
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
    if (widget.reminderTitle.text.isNotEmpty && widget.submitted.value) {
      _reminderTitleFormFieldKey.currentState?.validate();
    }
  }

  void _clearReminderTypeValidation() {
    if (widget.reminderTypeController.text.isNotEmpty &&
        widget.submitted.value) {
      _reminderTypeFormFieldKey.currentState?.validate();
    }
  }

  // Validation methods
  String? _validateTitle(String? value) {
    if (!widget.submitted.value) return null;
    if (value == null || value.isEmpty) {
      return "pleaseEnterReminderTitle".tr;
    }
    return null;
  }

  String? _validateType(String? value) {
    if (!widget.submitted.value) return null;
    if (value == null || value.isEmpty) {
      return "pleaseSelectReminderType".tr;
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

  String? _validateReminderEndDate(String? value) {
    if (!widget.submitted.value) return null;
    if (widget.controller.isReminderRepeat.value &&
        (value == null || value.isEmpty)) {
      return "pleaseSelectEndDateReminder".tr;
    }
    return null;
  }

  String? _validateRepeatType(String? value) {
    if (!widget.submitted.value) return null;
    if (widget.controller.isReminderRepeat.value &&
        (value == null || value.isEmpty)) {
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
            // Reminder Title
            Text("reminderTitle".tr),
            const SizedBox(height: 6),
            CustomFormField(
              key: _reminderTitleFormFieldKey,
              color: TColors.primary.withValues(alpha: .2),
              controller: widget.reminderTitle,
              labelText: '',
              keyboardType: TextInputType.text,
              validator: _validateTitle,
            ),
            const SizedBox(height: TSizes.spaceBtwInputFields),

            // Reminder Type
            Text("reminderType".tr),
            const SizedBox(height: 6),
            CustomDropdownWithImage(
              key: _reminderTypeFormFieldKey,
              color: TColors.white,
              selectedValue: widget.controller.selectedReminderType,
              items: widget.controller.eventTypeOptions,
              hintText: "tSelect".tr,
              onChanged: (value) {
                if (value != null) {
                  widget.controller.selectedReminderType.value = value;
                  widget.reminderTypeController.text = value;
                  _clearReminderTypeValidation();
                }
              },
              validator: _validateType,
            ),
            const SizedBox(height: TSizes.spaceBtwInputFields),

            // Reminder Date and Time Row
            Row(
              children: [
                // Reminder Date
                Expanded(
                  child: Column(
                    spacing: 6,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("reminderDate".tr),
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

                // Reminder Time
                Expanded(
                  child: Column(
                    spacing: 6,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("reminderTime".tr),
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

            // Repeat Section
            Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        spacing: 10,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            spacing: 10,
                            children: [
                              Text("repeat".tr),
                              Transform.scale(
                                scale: .5,
                                alignment: Alignment.centerLeft,
                                child: CupertinoSwitch(
                                  value:
                                      widget.controller.isReminderRepeat.value,
                                  onChanged: (newValue) {
                                    widget.controller.isReminderRepeat.value =
                                        newValue;
                                  },
                                  activeTrackColor: TColors.primary,
                                ),
                              ),
                            ],
                          ),
                          widget.controller.isReminderRepeat.value
                              ? Row(
                                  children: [
                                    const SizedBox(
                                        height: TSizes.spaceBtwInputFields),
                                    Expanded(
                                      child: CustomDropdownWithImage(
                                        color: TColors.primary
                                            .withValues(alpha: .2),
                                        selectedValue: widget
                                            .controller.selectedRepeatType,
                                        items:
                                            widget.controller.repeatTypeOptions,
                                        hintText: 'tSelect'.tr,
                                        onChanged: (value) {
                                          if (value != null) {
                                            widget.controller.selectedRepeatType
                                                .value = value;
                                          }
                                        },
                                        validator: _validateRepeatType,
                                      ),
                                    ),
                                    const SizedBox(
                                        width: TSizes.spaceBtwInputFields),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          FormField<String>(
                                            validator: _validateReminderEndDate,
                                            builder:
                                                (FormFieldState<String> field) {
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
                                                              calendarController,
                                                          initialMonth:
                                                              DateTime.now(),
                                                          onDateSelected:
                                                              (date) {
                                                            widget
                                                                .controller
                                                                .selectedReminderEndDate
                                                                .value = DateFormat(
                                                                    'yyyy-MM-dd')
                                                                .format(date);
                                                            field.didChange(widget
                                                                .controller
                                                                .selectedReminderEndDate
                                                                .value);
                                                          },
                                                        ),
                                                      );
                                                    },
                                                    child: Container(
                                                      height: 60,
                                                      width: double.infinity,
                                                      decoration: BoxDecoration(
                                                        color: TColors.primary
                                                            .withValues(
                                                                alpha: .2),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(10),
                                                        border: Border.all(
                                                          color: field.hasError
                                                              ? TColors.error
                                                              : TColors.primary,
                                                          width: 1.5,
                                                        ),
                                                      ),
                                                      child: Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                                horizontal: 12,
                                                                vertical: 20),
                                                        child: Row(
                                                          spacing: 8,
                                                          children: [
                                                            TIconSvg.buildSvgPicture(
                                                                src:
                                                                    'assets/icons/solar-calendar.svg'),
                                                            Text(
                                                              widget
                                                                      .controller
                                                                      .selectedReminderEndDate
                                                                      .value
                                                                      .isEmpty
                                                                  ? "endRecurring"
                                                                      .tr
                                                                  : widget
                                                                      .controller
                                                                      .selectedReminderEndDate
                                                                      .value,
                                                              style: TextStyle(
                                                                color: widget
                                                                        .controller
                                                                        .selectedReminderEndDate
                                                                        .value
                                                                        .isEmpty
                                                                    ? TColors
                                                                        .textHintColor
                                                                    : null,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w400,
                                                                fontFamily:
                                                                    'PublicSans',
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
                                                          const EdgeInsets.only(
                                                              left: 12, top: 5),
                                                      child: Text(
                                                        field.errorText!,
                                                        style: const TextStyle(
                                                            color:
                                                                TColors.error,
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
                                )
                              : const SizedBox.shrink()
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: TSizes.spaceBtwInputFields),

            // Notes
            Text("notes".tr),
            const SizedBox(height: 6),
            CustomFormField(
              color: TColors.primary.withValues(alpha: .2),
              controller: widget.reminderNotes,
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
