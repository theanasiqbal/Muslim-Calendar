import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:muslim_calendar/common/widgets/TIconSvg.dart';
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

  @override
  void initState() {
    _controller.checkAccessToken();
    super.initState();
    _eventLocation.text = UserPreferencesUtils.city;
  }

  @override
  void dispose() {
    // controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
          title: "1447",
          showLeading: false,
          showOtherIcons: false,
          onViewTypeTap: () {
            showViewTypeMenu(Get.context!);
          }),
      body: Form(
        key: _controller.formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Obx(() {
            if (_controller.showSignUpBanner.value) {
              Future.delayed(Duration.zero, () {
                showDialog(
                  barrierDismissible: false,
                  context: context,
                  builder: (context) => const showLoginBanner(),
                );
              });
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionHeader(),
                const SizedBox(height: TSizes.spaceBtwInputFields),
                Text(_controller.isRemainder.value
                    ? "Event Title"
                    : "Reminder Title"),
                const SizedBox(
                  height: 6,
                ),
                CustomFormField(
                  color: TColors.primary.withValues(alpha: .2),
                  controller: _eventTitle, // Add controller
                  labelText: '',
                  // _controller.isRemainder.value
                  //     ? 'e.g Cultural Event'
                  //     : 'e.g Bring Coffee',
                  keyboardType: TextInputType.text,
                  validator: _validationUtils.validateTitle,
                ),
                const SizedBox(height: TSizes.spaceBtwInputFields),
                Text(_controller.isRemainder.value
                    ? "Event Type"
                    : "Reminder Type"),
                const SizedBox(
                  height: 6,
                ),
                CustomDropdownWithImage(
                  color: TColors.white,
                  selectedValue: _controller.selectedEventType,
                  items: _controller.eventTypeOptions,
                  hintText: 'tSelect'.tr,
                  onChanged: (value) {
                    if (value != null) {
                      _controller.selectedEventType.value = value;
                    }
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please select an event type';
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
                                ? "Event Date"
                                : "Reminder Date",
                          ),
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
                    // Event Time
                    const SizedBox(width: TSizes.spaceBtwInputFields),

                    Expanded(
                      child: Column(
                        spacing: 6,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _controller.isRemainder.value
                                ? "Event Time"
                                : "Reminder Time",
                          ),
                          FormField<String>(
                            validator: (value) {
                              if (_controller.selectedEventTime.value.isEmpty) {
                                return 'Please select a time';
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
                                      field.didChange(
                                          _controller.selectedEventTime.value);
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
                                                  .error // red border if invalid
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
                                            const Icon(
                                              Icons.access_time,
                                              size: 20,
                                              color: TColors.primary,
                                            ),
                                            Text(
                                              _controller.selectedEventTime
                                                      .value.isEmpty
                                                  ? "Select time"
                                                  : _controller
                                                      .selectedEventTime.value,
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
                _controller.isRemainder.value
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        // spacing: 10,
                        children: [
                          const SizedBox(height: TSizes.spaceBtwInputFields),
                          const Text("Event Location"),
                          const SizedBox(
                            height: 5,
                          ),
                          CustomFormField(
                            controller: _eventLocation, // Add controller
                            labelText: 'Video Conference or Location',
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
                          Row(
                            spacing: 10,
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
                                      ),
                                      const SizedBox(
                                        height: 10,
                                      ),
                                      CustomDropdownWithImage(
                                        color: TColors.primary
                                            .withValues(alpha: .2),
                                        selectedValue:
                                            _controller.selectedRepeatRecurring,
                                        items: _controller
                                            .recurringRepeatTypeOptions,
                                        hintText: 'End Recurring',
                                        onChanged: (value) {
                                          if (value != null) {
                                            _controller.selectedRepeatRecurring
                                                .value = value;
                                          }
                                        },
                                      ),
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
                                      GestureDetector(
                                        onTap: () {
                                          showDialog(
                                            context: context,
                                            builder: (context) =>
                                                MonthCalendarPopup(
                                              controller: controller,
                                              initialMonth: DateTime.now(),
                                              onDateSelected: (date) {
                                                // Update your selected date here
                                                _controller.selectedEventDate
                                                        .value =
                                                    DateFormat('yyyy-MM-dd')
                                                        .format(date);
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
                                              color: TColors
                                                  .primary, // Color of the border
                                              width:
                                                  1.5, // Thickness of the border
                                            ),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 12, vertical: 0),
                                            child: Row(
                                              spacing: 8,
                                              children: [
                                                TIconSvg.buildSvgPicture(
                                                    height: 17,
                                                    src:
                                                        'assets/icons/solar-calendar.svg'),
                                                Text(
                                                  _controller
                                                      .selectedEventStartDate
                                                      .value,
                                                  style: const TextStyle(
                                                      color:
                                                          TColors.textHintColor,
                                                      fontWeight:
                                                          FontWeight.w400,
                                                      fontFamily: 'PublicSans'),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(
                                        height: 10,
                                      ),
                                      GestureDetector(
                                        onTap: () {
                                          showDialog(
                                            context: context,
                                            builder: (context) =>
                                                MonthCalendarPopup(
                                              controller: controller,
                                              initialMonth: DateTime.now(),
                                              onDateSelected: (date) {
                                                // Update your selected date here
                                                _controller.selectedEventDate
                                                        .value =
                                                    DateFormat('yyyy-MM-dd')
                                                        .format(date);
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
                                              color: TColors
                                                  .primary, // Color of the border
                                              width:
                                                  1.5, // Thickness of the border
                                            ),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 12, vertical: 0),
                                            child: Row(
                                              spacing: 8,
                                              children: [
                                                TIconSvg.buildSvgPicture(
                                                    height: 17,
                                                    src:
                                                        'assets/icons/solar-calendar.svg'),
                                                Text(
                                                  _controller
                                                      .selectedEventEndDate
                                                      .value,
                                                  style: const TextStyle(
                                                      color:
                                                          TColors.textHintColor,
                                                      fontWeight:
                                                          FontWeight.w400,
                                                      fontFamily: 'PublicSans'),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      )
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
                                        const Text("Repeat"),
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
                                                ),
                                              ),
                                              const SizedBox(
                                                  width: TSizes
                                                      .spaceBtwInputFields),
                                              Expanded(
                                                child: CustomFormField(
                                                  color: TColors.primary
                                                      .withValues(alpha: .2),
                                                  controller:
                                                      _eventTitle, // Add controller
                                                  labelText: 'End Repeat',
                                                  keyboardType: TextInputType
                                                      .emailAddress,
                                                  validator: _validationUtils
                                                      .validateEmail,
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
                          const Text("Alert"),
                          const SizedBox(
                            height: 5,
                          ),
                          CustomDropdownWithImage(
                            color: TColors.white,
                            selectedValue: _controller.selectedAlertType,
                            items: _controller.alertTypeOptions,
                            hintText: 'Select',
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
                          const Text("Tag"),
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
                const Text("Notes"),
                const SizedBox(
                  height: 6,
                ),
                CustomFormField(
                  controller: _eventNotes, // Add controller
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
                        title: 'Add',
                        onPressed: () async {
                          _controller.createEvent(
                            eventTitle: _eventTitle,
                            eventLocation: _eventLocation,
                            eventTag: _eventTag,
                            eventNotes: _eventNotes,
                          );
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
              text: "Event",
              isSelected: _controller.isRemainder.value,
              onTap: () => _controller.isRemainder.value = true,
            ),
          ),
          Expanded(
            child: _buildTab(
              text: "Reminder",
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
            const Text(
              "To save your events and sync them across devices, you’ll need to sign up.",
              textAlign: TextAlign.center,
            ),
            ActionButtonWidget(
              backgroundColor: TColors.primary,
              title: 'Bismillah, let’s begin',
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
