import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:muslim_calendar/common/widgets/TIconSvg.dart';
import 'package:muslim_calendar/common/widgets/customSnackbar.dart';
import 'package:muslim_calendar/utils/validators/validation.dart';
import '../../../common/widgets/ActionButtonWidget.dart';
import '../../../common/widgets/customDropDrown.dart';
import '../../../common/widgets/custom_app_bar.dart';
import '../../../common/widgets/onBoarding/customFormField.dart';
import '../../../common/widgets/viewTypeSelector.dart';
import '../../../controllers/commonControllers/ActionButtonController.dart';
import '../../../controllers/features/calenderController.dart';
import '../../../controllers/features/event_controller/eventController.dart';
import '../../../routes/app_routes.dart';
import '../../../utils/constants/colors.dart';
import '../../../utils/constants/image_strings.dart';
import '../../../utils/constants/sizes.dart';
import '../../../utils/helpers/user_preference.dart';
import '../../../utils/loaders/circular_loader.dart';
import 'month_calendar_popup.dart';

class CreateEventScreen extends StatefulWidget {
  const CreateEventScreen({super.key});

  @override
  State<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends State<CreateEventScreen> {
  final EventController _controller = EventController();
  final ValidationUtils _validationUtils = ValidationUtils();
  final buttonController1 = Get.put(ActionButtonController(), tag: 'btn1');

  final HijriCalendarController controller = Get.put(HijriCalendarController());

  final TextEditingController _eventTitle = TextEditingController();
  late final TextEditingController _eventLocation = TextEditingController();
  final TextEditingController _eventTag = TextEditingController();
  final TextEditingController _eventNotes = TextEditingController();

// Reminder controllers
  final TextEditingController _reminderTitle = TextEditingController();
  final TextEditingController _reminderNotes = TextEditingController();

  final TextEditingController _eventTypeController = TextEditingController();
  final TextEditingController _reminderTypeController = TextEditingController();

  final GlobalKey<FormFieldState> _titleFormFieldKey =
      GlobalKey<FormFieldState>();
  final GlobalKey<FormFieldState> _typeFormFieldKey =
      GlobalKey<FormFieldState>();

  // Replace the single formKey with separate ones
  final GlobalKey<FormState> _eventFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _reminderFormKey = GlobalKey<FormState>();

// Event form field keys
  final GlobalKey<FormFieldState> _eventTitleFormFieldKey =
      GlobalKey<FormFieldState>();
  final GlobalKey<FormFieldState> _eventTypeFormFieldKey =
      GlobalKey<FormFieldState>();

// Reminder form field keys (separate from event keys)
  final GlobalKey<FormFieldState> _reminderTitleFormFieldKey =
      GlobalKey<FormFieldState>();
  final GlobalKey<FormFieldState> _reminderTypeFormFieldKey =
      GlobalKey<FormFieldState>();

  @override
  void initState() {
    _controller.checkAccessToken();
    super.initState();
    _eventLocation.text = UserPreferencesUtils.city;

    // Add these listeners to clear validation errors on text change
    _eventTitle.addListener(_clearEventTitleValidation);
    _reminderTitle.addListener(_clearReminderTitleValidation);
    _eventTypeController.addListener(_clearEventTypeValidation);
    _reminderTypeController.addListener(_clearReminderTypeValidation);
  }

  @override
  void dispose() {
    // controller.dispose();
    _eventTitle.dispose();
    _eventLocation.dispose();
    _eventTag.dispose();
    _eventNotes.dispose();
    _reminderTitle.dispose();
    _reminderNotes.dispose();
    _eventTypeController.dispose();
    _reminderTypeController.dispose();
    super.dispose();
  }

  TextEditingController get _titleController {
    return _controller.isRemainder.value ? _eventTitle : _reminderTitle;
  }

  TextEditingController get _notesController {
    return _controller.isRemainder.value ? _eventNotes : _reminderNotes;
  }

  TextEditingController get _typeController {
    return _controller.isRemainder.value
        ? _eventTypeController
        : _reminderTypeController;
  }

  void _clearEventTitleValidation() {
    if (_eventTitleFormFieldKey.currentState != null) {
      _eventTitleFormFieldKey.currentState!.didChange(_eventTitle.text);
    }
  }

  void _clearReminderTitleValidation() {
    if (_reminderTitleFormFieldKey.currentState != null) {
      _reminderTitleFormFieldKey.currentState!.didChange(_reminderTitle.text);
    }
  }

  void _clearEventTypeValidation() {
    if (_eventTypeFormFieldKey.currentState != null) {
      _eventTypeFormFieldKey.currentState!.didChange(_eventTypeController.text);
    }
  }

  void _clearReminderTypeValidation() {
    if (_reminderTypeFormFieldKey.currentState != null) {
      _reminderTypeFormFieldKey.currentState!
          .didChange(_reminderTypeController.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
          title: "createEventYear".tr,
          showLeading: false,
          showOtherIcons: false,
          onViewTypeTap: () {
            showViewTypeMenu(Get.context!);
          }),
      body: Form(
        key: _controller.isRemainder.value ? _eventFormKey : _reminderFormKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Obx(() {
            // Update your dialog in the build method:
            if (_controller.showSignUpBanner.value) {
              Future.delayed(Duration.zero, () {
                showDialog(
                  barrierDismissible: false, // Already correct
                  context: context,
                  builder: (context) => const PopScope(
                    // Use PopScope instead
                    canPop: false, // Prevent back button
                    child: showLoginBanner(),
                  ),
                );
              });
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionHeader(),
                const SizedBox(height: TSizes.spaceBtwInputFields),
                Text(_controller.isRemainder.value
                    ? "eventTitle".tr
                    : "reminderTitle".tr),
                const SizedBox(
                  height: 6,
                ),
                CustomFormField(
                  key: _controller.isRemainder.value
                      ? _eventTitleFormFieldKey
                      : _reminderTitleFormFieldKey,

                  color: TColors.primary.withValues(alpha: .2),
                  controller: _titleController, // Add controller
                  labelText: '',
                  // _controller.isRemainder.value
                  //     ? 'e.g Cultural Event'
                  //     : 'e.g Bring Coffee',
                  keyboardType: TextInputType.text,
                  validator: (value) => _validationUtils.validateTitle(value,
                      contextTitle: _controller.isRemainder.value
                          ? "eventTab".tr
                          : "reminderTab".tr),
                ),
                const SizedBox(height: TSizes.spaceBtwInputFields),
                Text(_controller.isRemainder.value
                    ? "eventType".tr
                    : "reminderType".tr),
                const SizedBox(
                  height: 6,
                ),
                CustomDropdownWithImage(
                  key: _controller.isRemainder.value
                      ? _eventTypeFormFieldKey
                      : _reminderTypeFormFieldKey,

                  color: TColors.white,
                  selectedValue: _controller.isRemainder.value
                      ? _controller.selectedEventType
                      : _controller
                          .selectedReminderType, // You'll need this in your controller
                  items: _controller.eventTypeOptions,
                  hintText: "tSelect".tr,
                  onChanged: (value) {
                    if (value != null) {
                      if (_controller.isRemainder.value) {
                        _controller.selectedEventType.value = value;
                        _eventTypeController.text = value;
                      } else {
                        _controller.selectedReminderType.value =
                            value; // Add this to your controller
                        _reminderTypeController.text = value;
                      }
                    }
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return _controller.isRemainder.value
                          ? "pleaseSelectEventType".tr
                          : "pleaseSelectReminderType".tr;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: TSizes.spaceBtwInputFields),
                Row(
                  children: [
                    // Event Date
                    Expanded(
                      child: Column(
                        spacing: 6,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _controller.isRemainder.value
                                ? "eventDate".tr
                                : "reminderDate".tr,
                          ),
                          FormField<String>(
                            validator: (value) {
                              if (_controller.selectedEventDate.value.isEmpty) {
                                return "pleaseSelectDate".tr;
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
                                          controller: controller,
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
                                              ? TColors
                                                  .error // show red border if validation fails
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
                                              _controller.selectedEventDate
                                                      .value.isEmpty
                                                  ? "selectDate".tr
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
                    // Event Time
                    const SizedBox(width: TSizes.spaceBtwInputFields),

                    Expanded(
                        child: Column(
                      spacing: 6,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _controller.isRemainder.value
                              ? "eventTime".tr
                              : "reminderTime".tr,
                        ),
                        FormField<String>(
                          validator: (value) {
                            if (_controller.displayEventTime.value.isEmpty) {
                              return "pleaseSelectTime".tr;
                            }
                            return null;
                          },
                          builder: (FormFieldState<String> field) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                GestureDetector(
                                  onTap: () async {
                                    await _controller.selectTime(context);
                                    // Mark the form field as changed (API value for submission)
                                    field.didChange(
                                        _controller.selectedEventTime.value);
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
                                            ? TColors
                                                .error // red border if invalid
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
                                          Text(
                                            _controller.displayEventTime.value
                                                    .isEmpty
                                                ? "selectTime".tr
                                                : _controller.displayEventTime
                                                    .value, // 👈 12-hr format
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
                    )),
                  ],
                ),
                _controller.isRemainder.value
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        // spacing: 10,
                        children: [
                          const SizedBox(height: TSizes.spaceBtwInputFields),
                          Text("eventLocation".tr),
                          const SizedBox(
                            height: 5,
                          ),
                          CustomFormField(
                            controller: _eventLocation, // Add controller
                            labelText: "eventLocationHint".tr,
                            keyboardType: TextInputType.text,
                            validator: _validationUtils.validateLocation,
                          ),
                        ],
                      )
                    : const SizedBox.shrink(),
                const SizedBox(height: TSizes.spaceBtwInputFields),
                _controller.isRemainder.value
                    ? Row(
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
                                  value: _controller.isRepeat.value,
                                  onChanged: (newValue) {
                                    _controller.isRepeat.value = newValue;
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
                                  value: _controller.isAllDay.value,
                                  onChanged: (newValue) {
                                    _controller.isAllDay.value = newValue;
                                  },
                                  activeTrackColor: TColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      )
                    : const SizedBox.shrink(),
                _controller.isRemainder.value
                    ? Row(
                        children: [
                          // Event Date
                          _controller.isRepeat.value
                              ? Expanded(
                                  child: Column(
                                    // spacing: 10,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      CustomDropdownWithImage(
                                        color: TColors.primary
                                            .withValues(alpha: .2),
                                        selectedValue:
                                            _controller.selectedRepeatType,
                                        items: _controller.repeatTypeOptions,
                                        hintText: 'tSelect'.tr,
                                        onChanged: (value) {
                                          if (value != null) {
                                            _controller.selectedRepeatType
                                                .value = value;
                                          }
                                        },
                                        validator: (value) {
                                          if (value == null || value.isEmpty) {
                                            return "selectRepeatType".tr;
                                          }
                                          return null;
                                        },
                                      ),
                                      const SizedBox(
                                        height: 10,
                                      ),

// Replace the CustomDropdownWithImage for selectedRepeatRecurring with this:

                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          FormField<String>(
                                            validator: (value) {
                                              if (_controller
                                                  .selectedEventRecurringEndDate
                                                  .value
                                                  .isEmpty) {
                                                return "pleaseSelectRecurringEndDate"
                                                    .tr;
                                              }
                                              return null;
                                            },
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
                                                              controller,
                                                          initialMonth:
                                                              DateTime.now(),
                                                          onDateSelected:
                                                              (date) {
                                                            _controller
                                                                .selectedEventRecurringEndDate
                                                                .value = DateFormat(
                                                                    'yyyy-MM-dd')
                                                                .format(date);
                                                            field.didChange(
                                                                _controller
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
                                                                horizontal: 12),
                                                        child: Row(
                                                          spacing: 8,
                                                          children: [
                                                            TIconSvg
                                                                .buildSvgPicture(
                                                              height: 17,
                                                              src:
                                                                  'assets/icons/solar-calendar.svg',
                                                            ),
                                                            Text(
                                                              _controller
                                                                      .selectedEventRecurringEndDate
                                                                      .value
                                                                      .isEmpty
                                                                  ? "endRecurring"
                                                                      .tr
                                                                  : _controller
                                                                      .selectedEventRecurringEndDate
                                                                      .value,
                                                              style: TextStyle(
                                                                color: _controller
                                                                        .selectedEventRecurringEndDate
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
                                      )
                                    ],
                                  ),
                                )
                              : const Expanded(child: SizedBox.shrink()),
                          // Event Time
                          const SizedBox(width: TSizes.spaceBtwInputFields),

                          _controller.isAllDay.value
                              ? Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: [
                                      FormField<String>(
                                        validator: (value) {
                                          if (_controller.selectedEventStartDate
                                              .value.isEmpty) {
                                            return "pleaseSelectStartDate".tr;
                                          }
                                          return null;
                                        },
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
                                                      controller: controller,
                                                      initialMonth:
                                                          DateTime.now(),
                                                      onDateSelected: (date) {
                                                        _controller
                                                            .selectedEventStartDate
                                                            .value = DateFormat(
                                                                'yyyy-MM-dd')
                                                            .format(date);

                                                        // Important: notify FormField that value changed
                                                        field.didChange(_controller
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
                                                        BorderRadius.circular(
                                                            10),
                                                    border: Border.all(
                                                      color: field.hasError
                                                          ? TColors.error
                                                          : TColors.primary,
                                                      width: 1.5,
                                                    ),
                                                  ),
                                                  child: Padding(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 12),
                                                    child: Row(
                                                      spacing: 8,
                                                      children: [
                                                        TIconSvg
                                                            .buildSvgPicture(
                                                          height: 17,
                                                          src:
                                                              'assets/icons/solar-calendar.svg',
                                                        ),
                                                        Text(
                                                          _controller
                                                                  .selectedEventStartDate
                                                                  .value
                                                                  .isEmpty
                                                              ? "startDate".tr
                                                              : _controller
                                                                  .selectedEventStartDate
                                                                  .value,
                                                          style:
                                                              const TextStyle(
                                                            color: TColors
                                                                .textHintColor,
                                                            fontWeight:
                                                                FontWeight.w400,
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
                                      const SizedBox(
                                        height: 10,
                                      ),
                                      FormField<String>(
                                        validator: (value) {
                                          if (_controller.selectedEventEndDate
                                              .value.isEmpty) {
                                            return "pleaseSelectEndDate".tr;
                                          }
                                          return null;
                                        },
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
                                                      controller: controller,
                                                      initialMonth:
                                                          DateTime.now(),
                                                      onDateSelected: (date) {
                                                        _controller
                                                            .selectedEventEndDate
                                                            .value = DateFormat(
                                                                'yyyy-MM-dd')
                                                            .format(date);

                                                        // Important: notify FormField that value changed
                                                        field.didChange(_controller
                                                            .selectedEventEndDate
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
                                                        BorderRadius.circular(
                                                            10),
                                                    border: Border.all(
                                                      color: field.hasError
                                                          ? TColors.error
                                                          : TColors.primary,
                                                      width: 1.5,
                                                    ),
                                                  ),
                                                  child: Padding(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 12),
                                                    child: Row(
                                                      spacing: 8,
                                                      children: [
                                                        TIconSvg
                                                            .buildSvgPicture(
                                                          height: 17,
                                                          src:
                                                              'assets/icons/solar-calendar.svg',
                                                        ),
                                                        Text(
                                                          _controller
                                                                  .selectedEventEndDate
                                                                  .value
                                                                  .isEmpty
                                                              ? "endDate".tr
                                                              : _controller
                                                                  .selectedEventEndDate
                                                                  .value,
                                                          style:
                                                              const TextStyle(
                                                            color: TColors
                                                                .textHintColor,
                                                            fontWeight:
                                                                FontWeight.w400,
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
                      )
                    : Column(
                        children: [
                          Row(
                            children: [
                              // Event Date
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
                                            value: _controller
                                                .isReminderRepeat.value,
                                            onChanged: (newValue) {
                                              _controller.isReminderRepeat
                                                  .value = newValue;
                                            },
                                            activeTrackColor: TColors.primary,
                                          ),
                                        ),
                                      ],
                                    ),
                                    _controller.isReminderRepeat.value
                                        ? Row(
                                            children: [
                                              const SizedBox(
                                                  height: TSizes
                                                      .spaceBtwInputFields),
                                              Expanded(
                                                child: CustomDropdownWithImage(
                                                  color: TColors.primary
                                                      .withValues(alpha: .2),
                                                  selectedValue: _controller
                                                      .selectedRepeatType,
                                                  items: _controller
                                                      .repeatTypeOptions,
                                                  hintText: 'tSelect'.tr,
                                                  onChanged: (value) {
                                                    if (value != null) {
                                                      _controller
                                                          .selectedRepeatType
                                                          .value = value;
                                                    }
                                                  },
                                                  validator: (value) {
                                                    if (value == null ||
                                                        value.isEmpty) {
                                                      return "selectRepeatType"
                                                          .tr;
                                                    }
                                                    return null;
                                                  },
                                                ),
                                              ),
                                              const SizedBox(
                                                  width: TSizes
                                                      .spaceBtwInputFields),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    FormField<String>(
                                                      validator: (value) {
                                                        if (_controller
                                                            .selectedReminderEndDate
                                                            .value
                                                            .isEmpty) {
                                                          return "pleaseSelectEndDateReminder"
                                                              .tr;
                                                        }
                                                        return null;
                                                      },
                                                      builder: (FormFieldState<
                                                              String>
                                                          field) {
                                                        return Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            GestureDetector(
                                                              onTap: () {
                                                                showDialog(
                                                                  context:
                                                                      context,
                                                                  builder:
                                                                      (context) =>
                                                                          MonthCalendarPopup(
                                                                    controller:
                                                                        controller,
                                                                    initialMonth:
                                                                        DateTime
                                                                            .now(),
                                                                    onDateSelected:
                                                                        (date) {
                                                                      _controller
                                                                          .selectedReminderEndDate
                                                                          .value = DateFormat(
                                                                              'yyyy-MM-dd')
                                                                          .format(
                                                                              date);
                                                                      field.didChange(_controller
                                                                          .selectedReminderEndDate
                                                                          .value);
                                                                    },
                                                                  ),
                                                                );
                                                              },
                                                              child: Container(
                                                                height: 60,
                                                                width: double
                                                                    .infinity,
                                                                decoration:
                                                                    BoxDecoration(
                                                                  color: TColors
                                                                      .primary
                                                                      .withValues(
                                                                          alpha:
                                                                              .2),
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              10),
                                                                  border: Border
                                                                      .all(
                                                                    color: field.hasError
                                                                        ? TColors
                                                                            .error
                                                                        : TColors
                                                                            .primary,
                                                                    width: 1.5,
                                                                  ),
                                                                ),
                                                                child: Padding(
                                                                  padding: const EdgeInsets
                                                                      .symmetric(
                                                                      horizontal:
                                                                          12,
                                                                      vertical:
                                                                          20),
                                                                  child: Row(
                                                                    spacing: 8,
                                                                    children: [
                                                                      TIconSvg.buildSvgPicture(
                                                                          src:
                                                                              'assets/icons/solar-calendar.svg'),
                                                                      Text(
                                                                        _controller.selectedReminderEndDate.value.isEmpty
                                                                            ? "endRecurring".tr
                                                                            : _controller.selectedReminderEndDate.value,
                                                                        style:
                                                                            TextStyle(
                                                                          color: _controller.selectedReminderEndDate.value.isEmpty
                                                                              ? TColors.textHintColor
                                                                              : null,
                                                                          fontWeight:
                                                                              FontWeight.w400,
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
                                                                    const EdgeInsets
                                                                        .only(
                                                                        left:
                                                                            12,
                                                                        top: 5),
                                                                child: Text(
                                                                  field
                                                                      .errorText!,
                                                                  style: const TextStyle(
                                                                      color: TColors
                                                                          .error,
                                                                      fontSize:
                                                                          12),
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
                _controller.isRemainder.value
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: TSizes.spaceBtwInputFields),
                          Text("alert".tr),
                          const SizedBox(
                            height: 5,
                          ),
                          CustomDropdownWithImage(
                            color: TColors.white,
                            selectedValue: _controller.selectedAlertType,
                            items: _controller.alertTypeOptions,
                            hintText: 'tSelect'.tr,
                            onChanged: (value) {
                              if (value != null) {
                                _controller.selectedAlertType.value = value;
                              }
                            },
                          ),
                        ],
                      )
                    : const SizedBox.shrink(),
                _controller.isRemainder.value
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: TSizes.spaceBtwInputFields),
                          Text("tag".tr),
                          const SizedBox(
                            height: 6,
                          ),
                          CustomFormField(
                            color: TColors.primary.withValues(alpha: .2),
                            controller: _eventTag, // Add controller
                            labelText: '',
                            keyboardType: TextInputType.text,
                            validator: _validationUtils.validateTag,
                          ),
                        ],
                      )
                    : const SizedBox.shrink(),
                const SizedBox(height: TSizes.spaceBtwInputFields),
                Text("notes".tr),
                const SizedBox(
                  height: 6,
                ),
                CustomFormField(
                  controller: _notesController, // Add controller
                  labelText: '',
                  keyboardType: TextInputType.text,
                  validator: _validationUtils.validateNotes,
                  minLines: 3,
                  maxLines: 20,
                ),
                const SizedBox(height: TSizes.spaceBtwInputFields),
                _controller.isLoading.value
                    ? const Center(
                        child: TCircularLoader(
                          foregroundColor: TColors.primary,
                          size: 34,
                        ),
                      )
                    : ActionButtonWidget(
                        backgroundColor: TColors.primary,
                        textColor: TColors.white,
                        title: "addButton".tr,
                        // onPressed: () async {
                        //   // FIXED: Corrected the form key selection logic
                        //   final currentFormKey = _controller.isRemainder.value
                        //       ? _eventFormKey // ✅ When isRemainder=true (Event tab), use event form
                        //       : _reminderFormKey; // ✅ When isRemainder=false (Reminder tab), use reminder form

                        //   // Add null check before validation
                        //   if (currentFormKey.currentState != null &&
                        //       currentFormKey.currentState!.validate()) {
                        //     _controller.isRemainder.value
                        //         ? _controller.createEvent(
                        //             eventTitle: _eventTitle,
                        //             eventLocation: _eventLocation,
                        //             eventTag: _eventTag,
                        //             eventNotes: _eventNotes,
                        //           )
                        //         : _controller.createReminder(
                        //             eventReminder: _reminderTitle,
                        //             eventNotes: _reminderNotes,
                        //           );
                        //   } else {
                        //     // Debug: Print which form key is being used
                        //     debugPrint(
                        //         'Form validation failed. Using form key: ${_controller.isRemainder.value ? "EVENT" : "REMINDER"}');
                        //     debugPrint(
                        //         'Form state is null: ${currentFormKey.currentState == null}');
                        //   }
                        // },
                        onPressed: () async {
                          bool isValid = true;
                          String errorMessage = '';

                          if (_controller.isRemainder.value) {
                            // Event validation
                            if (_eventTitle.text.trim().isEmpty) {
                              errorMessage = "pleaseEnterEventTitle".tr;
                              isValid = false;
                            } else if (_controller
                                .selectedEventType.value.isEmpty) {
                              errorMessage = "pleaseSelectEventType".tr;
                              isValid = false;
                            } else if (_controller
                                .selectedEventDate.value.isEmpty) {
                              errorMessage = "pleaseSelectDate".tr;
                              isValid = false;
                            } else if (_controller
                                .displayEventTime.value.isEmpty) {
                              errorMessage = "pleaseSelectTime".tr;
                              isValid = false;
                            }
                          } else {
                            // Reminder validation
                            if (_reminderTitle.text.trim().isEmpty) {
                              errorMessage = "pleaseEnterReminderTitle".tr;
                              isValid = false;
                            } else if (_controller
                                .selectedReminderType.value.isEmpty) {
                              errorMessage = "pleaseSelectReminderType".tr;
                              isValid = false;
                            } else if (_controller
                                .selectedEventDate.value.isEmpty) {
                              errorMessage = "pleaseSelectDate".tr;
                              isValid = false;
                            } else if (_controller
                                .displayEventTime.value.isEmpty) {
                              errorMessage = "pleaseSelectTime".tr;
                              isValid = false;
                            }
                          }

                          if (isValid) {
                            _controller.isRemainder.value
                                ? _controller.createEvent(
                                    eventTitle: _eventTitle,
                                    eventLocation: _eventLocation,
                                    eventTag: _eventTag,
                                    eventNotes: _eventNotes,
                                  )
                                : _controller.createReminder(
                                    eventReminder: _reminderTitle,
                                    eventNotes: _reminderNotes,
                                  );
                          } else {
                            CustomSnackBar.showError(
                                message: "Fill up the fields");
                          }
                        },
                        controller: Get.find(tag: 'btn1'),
                      ),
                const SizedBox(height: TSizes.spaceBtwInputFields),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _buildSectionHeader() {
    return Obx(
      () => Row(
        children: [
          Expanded(
            child: _buildTab(
              text: "eventTab".tr,
              isSelected: _controller.isRemainder.value,
              onTap: () => _controller.isRemainder.value = true,
            ),
          ),
          Expanded(
            child: _buildTab(
              text: "reminderTab".tr,
              isSelected: !_controller.isRemainder.value,
              onTap: () => _controller.isRemainder.value = false,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTab({
    required String text,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color:
              isSelected ? TColors.grey.withOpacity(0.6) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Text(
          textAlign: TextAlign.center,
          text,
          style: const TextStyle(
            fontSize: 16,
            fontFamily: 'PublicSans',
            color: TColors.primary,
          ),
        ),
      ),
    );
  }
}

class showLoginBanner extends StatelessWidget {
  const showLoginBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final buttonController1 = Get.put(ActionButtonController(), tag: 'btn1');

    return Dialog(
      backgroundColor: TColors.white,
      insetPadding: const EdgeInsets.all(20),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 20,
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Image.asset(
              TImages.lightAppLogo,
              height: 60,
            ),
            Text(
              "loginBannerMessage".tr,
              textAlign: TextAlign.center,
            ),
            ActionButtonWidget(
              backgroundColor: TColors.primary,
              title: "loginBannerButton".tr,
              onPressed: () async {
                Get.offNamed(AppRoutes.loginScreen);
              },
              controller: buttonController1,
            ),
          ],
        ),
      ),
    );
  }
}
