import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:muslim_calendar/common/widgets/customSnackbar.dart';
import 'package:muslim_calendar/controllers/commonControllers/navController.dart';
import 'package:muslim_calendar/common/widgets/backHandler.dart';
import '../../../common/widgets/ActionButtonWidget.dart';
import '../../../common/widgets/custom_app_bar.dart';
import '../../../common/widgets/viewTypeSelector.dart';
import '../../../controllers/commonControllers/ActionButtonController.dart';
import '../../../controllers/features/event_controller/eventController.dart';
import '../../../routes/app_routes.dart';
import '../../../utils/constants/colors.dart';
import '../../../utils/constants/image_strings.dart';
import '../../../utils/constants/sizes.dart';
import '../../../utils/loaders/circular_loader.dart';
import 'eventForm.dart';
import 'reminderForm.dart';

class CreateEventScreen extends StatefulWidget {
  const CreateEventScreen({super.key});

  @override
  State<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends State<CreateEventScreen> {
  final EventController _controller = EventController();
  final buttonController1 = Get.put(ActionButtonController(), tag: 'btn1');

  // Separate form keys for event and reminder
  final GlobalKey<FormState> _eventFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _reminderFormKey = GlobalKey<FormState>();

  final RxBool _submitted = false.obs;

  // Text controllers for Event
  final TextEditingController _eventTitle = TextEditingController();
  final TextEditingController _eventLocation = TextEditingController();
  final TextEditingController _eventTag = TextEditingController();
  final TextEditingController _eventNotes = TextEditingController();
  final TextEditingController _eventTypeController = TextEditingController();

  // Text controllers for Reminder
  final TextEditingController _reminderTitle = TextEditingController();
  final TextEditingController _reminderNotes = TextEditingController();
  final TextEditingController _reminderTypeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.checkAccessToken();
  }

  @override
  void dispose() {
    // Dispose event controllers
    _eventTitle.dispose();
    _eventLocation.dispose();
    _eventTag.dispose();
    _eventNotes.dispose();
    _eventTypeController.dispose();

    // Dispose reminder controllers
    _reminderTitle.dispose();
    _reminderNotes.dispose();
    _reminderTypeController.dispose();

    super.dispose();
  }

  Future<void> _handleSubmit() async {
    _submitted.value = true;
    await Future.delayed(const Duration(milliseconds: 50));

    final formKey =
        _controller.isRemainder.value ? _eventFormKey : _reminderFormKey;

    if (formKey.currentState!.validate()) {
      bool isValid = true;

      if (_controller.isRemainder.value) {
        // Event specific validations
        if (_controller.isRepeat.value &&
            _controller.selectedRepeatType.value.isEmpty) {
          isValid = false;
          CustomSnackBar.showError(message: "selectRepeatType".tr);
        }
        if (_controller.isAllDay.value &&
            (_controller.selectedEventStartDate.value.isEmpty ||
                _controller.selectedEventEndDate.value.isEmpty)) {
          isValid = false;
          CustomSnackBar.showError(message: "pleaseSelectStartAndEndDate".tr);
        }
      } else {
        // Reminder specific validations
        if (_controller.isReminderRepeat.value &&
            _controller.selectedRepeatType.value.isEmpty) {
          isValid = false;
          CustomSnackBar.showError(message: "selectRepeatType".tr);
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
      }
    } else {
      CustomSnackBar.showError(message: "pleaseFillAllRequiredFields".tr);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BackHandler(
      child: Scaffold(
        appBar: CustomAppBar(
          title: "createEventYear".tr,
          showLeading: true,
          showOtherIcons: false,
          onLeadingTap: () {
            final navController = Get.find<NavController>();
            navController.resetIndex();
          },
          onViewTypeTap: () {
            showViewTypeMenu(Get.context!);
          },
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 56.0),
          child: Obx(() {
            // Show login banner if needed
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (_controller.showSignUpBanner.value) {
                _controller.showSignUpBanner.value = false; // prevent retrigger
                showDialog(
                  barrierDismissible: false,
                  context: Get.context!,
                  builder: (_) => const PopScope(
                    canPop: false,
                    child: ShowLoginBanner(),
                  ),
                );
              }
            });

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionHeader(),
                const SizedBox(height: TSizes.spaceBtwInputFields),

                // Event or Reminder Form
                _controller.isRemainder.value
                    ? EventForm(
                        formKey: _eventFormKey,
                        controller: _controller,
                        submitted: _submitted,
                        eventTitle: _eventTitle,
                        eventLocation: _eventLocation,
                        eventTag: _eventTag,
                        eventNotes: _eventNotes,
                        eventTypeController: _eventTypeController,
                      )
                    : ReminderForm(
                        formKey: _reminderFormKey,
                        controller: _controller,
                        submitted: _submitted,
                        reminderTitle: _reminderTitle,
                        reminderNotes: _reminderNotes,
                        reminderTypeController: _reminderTypeController,
                      ),

                const SizedBox(height: TSizes.spaceBtwInputFields),

                // Submit Button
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
                        onPressed: _handleSubmit,
                        controller: Get.find(tag: 'btn1'),
                      ),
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
              onTap: () {
                _submitted.value = false;
                _controller.isRemainder.value = true;
              },
            ),
          ),
          Expanded(
            child: _buildTab(
              text: "reminderTab".tr,
              isSelected: !_controller.isRemainder.value,
              onTap: () {
                _submitted.value = false;
                _controller.isRemainder.value = false;
              },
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

class ShowLoginBanner extends StatelessWidget {
  const ShowLoginBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final buttonController =
        Get.put(ActionButtonController(), tag: 'loginBannerBtn');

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
                // Close the dialog first
                Get.back();

                // Reset the banner flag
                final eventController = Get.find<EventController>();
                eventController.showSignUpBanner.value = false;

                // Navigate to login screen
                await Get.toNamed(AppRoutes.loginScreen,
                    arguments: {'fromEvent': true});
              },
              controller: buttonController,
            ),
          ],
        ),
      ),
    );
  }
}
