import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:muslim_calendar/common/widgets/delete_account_dialog.dart';
import 'package:muslim_calendar/common/widgets/TIconSvg.dart';
import 'package:muslim_calendar/common/widgets/custom_app_bar.dart';
import 'package:muslim_calendar/common/widgets/more/notification_selection_screen.dart';
import 'package:muslim_calendar/controllers/commonControllers/navController.dart';
import 'package:muslim_calendar/routes/app_routes.dart';
import 'package:muslim_calendar/utils/constants/colors.dart';
import 'package:muslim_calendar/utils/constants/image_strings.dart';
import 'package:muslim_calendar/views/features/More/change_password_screen.dart';
import 'package:muslim_calendar/views/features/More/edit_profile_screem.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../common/widgets/more/moreMenuTile.dart';
import '../../../common/widgets/customSnackbar.dart';
import '../../../common/widgets/more/languageSettingsScreen.dart';
import '../../../common/widgets/more/practiceSettingsScreen.dart';
import '../../../controllers/features/more/moreController.dart';
import 'package:muslim_calendar/common/widgets/backHandler.dart';

import '../../../services/hijri_local_notification_service.dart';

class MoreScreen extends StatefulWidget {
  const MoreScreen({super.key});

  @override
  State<MoreScreen> createState() => _MoreScreenState();
}

class _MoreScreenState extends State<MoreScreen> {
  final moreController = Get.put(MoreController());

  @override
  void initState() {
    super.initState();
    moreController.checkAccessToken();
  }

  @override
  Widget build(BuildContext context) {
    return BackHandler(
      child: Scaffold(
        appBar: CustomAppBar(
          title: '',
          showOtherIcons: false,
          showViewTypeIcon: false,
          showSearch: false,
          bgColor: TColors.primary,
          showDarkLogo: true,
          whiteArrow: true,
          showLeading: true,
          onLeadingTap: () {
            final navController = Get.find<NavController>();
            navController.resetIndex();
          },
        ),
        body: SafeArea(
          bottom: true, // Enable bottom safe area
          child: Obx(
            () {
              return Column(
                children: [
                  /// Profile Header
                  ProfileHeader(
                    name: moreController.isLogIn.value
                        ? moreController.userName.value
                        : "guestUser".tr,
                    imageUrl: moreController.isLogIn.value &&
                            moreController.userAvatar.value.isNotEmpty
                        ? moreController.userAvatar.value
                        : "", // Empty string to use placeholder
                    onEdit: () {
                      if (moreController.isLogIn.value) {
                        Get.to(() => const EditProfileScreen());
                      } else {
                        CustomSnackBar.showMessage(
                          message: 'loginRequiredMessage'.tr,
                        );
                      }
                    },
                    onLoginRegister: () {
                      Get.toNamed(AppRoutes.loginScreen);
                    },
                  ),

                  /// Menu List
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.only(
                          bottom: 56), // Add bottom padding for nav bar
                      children: [
                        moreController.isLogIn.value
                            ? MoreMenuTile(
                                icon: TIconSvg.buildSvgPicture(
                                    src: TImages.password),
                                title: 'changePassword'.tr,
                                onTap: () {
                                  Get.to(() => const ChangePasswordScreen());
                                },
                              )
                            : const SizedBox.shrink(),
                        // Padding(
                        //   padding: const EdgeInsets.symmetric(
                        //       horizontal: 16.0, vertical: 10),
                        //   child: Row(
                        //     mainAxisAlignment: MainAxisAlignment.start,
                        //     spacing: 20,
                        //     children: [
                        //       TIconSvg.buildSvgPicture(
                        //           src: TImages.notification),
                        //       Text('notifications'.tr,
                        //           style: Theme.of(context)
                        //               .textTheme
                        //               .labelLarge!
                        //               .copyWith(fontSize: 14)),
                        //       const Spacer(),
                        //       Transform.scale(
                        //         scale: .7,
                        //         alignment: Alignment.centerRight,
                        //         child: Obx(
                        //           () => Transform.scale(
                        //             scale: .7,
                        //             alignment: Alignment.centerRight,
                        //             child: CupertinoSwitch(
                        //               value: moreController
                        //                   .notificationsEnabled.value,
                        //               onChanged: (newValue) {
                        //                 moreController.notificationsEnabled
                        //                     .value = newValue;
                        //               },
                        //               activeTrackColor: TColors.primary,
                        //             ),
                        //           ),
                        //         ),
                        //       ),
                        //     ],
                        //   ),
                        // ),
                        MoreMenuTile(
                          icon: TIconSvg.buildSvgPicture(
                              src: TImages.notification),
                          title: 'Notification Settings'.tr,
                          onTap: () async {
                            await Get.to(() => NotificationSettingsScreen());
                          },
                        ),
                        MoreMenuTile(
                          icon: TIconSvg.buildSvgPicture(
                              src: TImages.languageSelection),
                          title: 'languageSettings'.tr,
                          onTap: () async {
                            await Get.to(() => LanguageSettingsScreen());
                          },
                        ),
                        MoreMenuTile(
                          icon: TIconSvg.buildSvgPicture(
                              src: TImages.changePractise),
                          title: 'updatePractise'.tr,
                          onTap: () async {

                            await Get.to(() => PracticeSettingsScreen());
                          },
                        ),
                        MoreMenuTile(
                          icon: TIconSvg.buildSvgPicture(
                              src: TImages.termsConditions),
                          title: 'blogs'.tr,
                          onTap: () async {
                            final url =
                                Uri.parse('https://muslimcalendar.app/blog/');
                            if (await canLaunchUrl(url)) {
                              await launchUrl(url,
                                  mode: LaunchMode.externalApplication);
                            } else {
                              // Handle the error if URL can't be launched
                              print("Could not launch $url");
                            }
                          },
                        ),
                        MoreMenuTile(
                          icon: TIconSvg.buildSvgPicture(
                              src: TImages.privacyPolicy),
                          title: 'privacyPolicy'.tr,
                          onTap: () async {
                            final url = Uri.parse(
                                'https://www.termsfeed.com/live/b400c53e-4fe1-43cd-89cb-9b61101c22ea');
                            if (await canLaunchUrl(url)) {
                              await launchUrl(url,
                                  mode: LaunchMode.externalApplication);
                            } else {
                              // Handle the error if URL can't be launched
                              print("Could not launch $url");
                            }
                          },
                        ),
                        MoreMenuTile(
                          icon: TIconSvg.buildSvgPicture(src: TImages.about),
                          title: 'about'.tr,
                          onTap: () async {
                            final url =
                                Uri.parse('https://muslimcalendar.app/');
                            if (await canLaunchUrl(url)) {
                              await launchUrl(url,
                                  mode: LaunchMode.externalApplication);
                            } else {
                              // Handle the error if URL can't be launched
                              print("Could not launch $url");
                            }
                          },
                        ),
                        MoreMenuTile(
                          icon: TIconSvg.buildSvgPicture(src: TImages.feedback),
                          title: 'feedbackSuggestions'.tr,
                          onTap: () async {
                            final Uri emailUri = Uri(
                              scheme: 'mailto',
                              path: 'hello@muslimcalendar.app',
                              // optional: you can add subject and body
                              // query: 'subject=Feedback&body=Hello',
                            );

                            if (await canLaunchUrl(emailUri)) {
                              await launchUrl(emailUri);
                            } else {
                              print("Could not open mail app");
                            }
                          },
                        ),
                        moreController.isLogIn.value
                            ? MoreMenuTile(
                                icon: TIconSvg.buildSvgPicture(
                                    src: TImages.deleteAccount),
                                title: 'deleteAccount'.tr,
                                onTap: () {
                                  Get.dialog(
                                    const DeleteAccountDialog(),
                                    barrierDismissible: false,
                                  );
                                },
                              )
                            : const SizedBox.shrink(),
                        moreController.isLogIn.value
                            ? MoreMenuTile(
                                icon:
                                    const Icon(Icons.logout, color: Colors.red),
                                title: 'signOut'.tr,
                                isDestructive: true,
                                onTap: () async{

                                  moreController.signOut();
                                },
                              )
                            : const SizedBox.shrink(),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

// New Login Prompt Dialog Widget
class ProfileHeader extends StatelessWidget {
  final String name;
  final String imageUrl;
  final VoidCallback onEdit;
  final VoidCallback onLoginRegister;

  const ProfileHeader({
    super.key,
    required this.name,
    required this.imageUrl,
    required this.onEdit,
    required this.onLoginRegister,
  });

  ImageProvider _getImageProvider() {
    if (imageUrl.isNotEmpty) {
      // Check if it's a local file path (saved locally)
      if (imageUrl.startsWith('/') || imageUrl.contains('data/user')) {
        final localFile = File(imageUrl);
        if (localFile.existsSync()) {
          return FileImage(localFile);
        }
      }

      // Check if it's a network URL (from server/login)
      if (imageUrl.startsWith('http://') || imageUrl.startsWith('https://')) {
        return NetworkImage(imageUrl);
      }
    }

    // Fallback to placeholder
    return const AssetImage('assets/icons/placeholderimage.png');
  }

  @override
  Widget build(BuildContext context) {
    final bool isGuest = name == 'guestUser'.tr;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 16),
      decoration: const BoxDecoration(color: TColors.primary),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          GestureDetector(
            onTap: isGuest ? onEdit : null,
            child: CircleAvatar(
              radius: 52,
              backgroundImage: _getImageProvider(),
              onBackgroundImageError: (exception, stackTrace) {
                // Handle image loading error silently
                print("Error loading avatar: $exception");
              },
            ),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: isGuest ? onEdit : null,
            child: Text(
              name,
              style: Theme.of(context)
                  .textTheme
                  .bodyLarge!
                  .copyWith(color: TColors.white, fontSize: 16),
            ),
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: isGuest ? onLoginRegister : onEdit,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(100),
                color: TColors.white.withValues(alpha: .3),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    name.isNotEmpty && name != 'guestUser'.tr
                        ? 'editProfile'.tr
                        : 'loginRegister'.tr,
                    style: const TextStyle(color: TColors.white),
                  ),
                  const Icon(Icons.keyboard_arrow_right, color: TColors.white),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
