import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:muslim_calendar/common/widgets/delete_account_dialog.dart';
import 'package:muslim_calendar/common/widgets/TIconSvg.dart';
import 'package:muslim_calendar/common/widgets/custom_app_bar.dart';
import 'package:muslim_calendar/routes/app_routes.dart';
import 'package:muslim_calendar/utils/constants/colors.dart';
import 'package:muslim_calendar/utils/constants/image_strings.dart';
import 'package:muslim_calendar/views/features/More/change_password_screen.dart';
import 'package:muslim_calendar/views/features/More/edit_profile_screem.dart';

import '../../../common/widgets/more/moreMenuTile.dart';
import '../../../controllers/features/more/moreController.dart';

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
    return Scaffold(
      appBar: CustomAppBar(
        title: '',
        showOtherIcons: false,
        bgColor: TColors.primary,
        showDarkLogo: true,
      ),
      body: Obx(
        () {
          return Column(
            children: [
              /// Profile Header
              ProfileHeader(
                name: moreController.isLogIn.value
                    ? moreController.userName.value
                    : "Guest User",
                imageUrl: moreController.isLogIn.value &&
                        moreController.userAvatar.value.isNotEmpty
                    ? moreController.userAvatar.value
                    : "", // Empty string to use placeholder
                onEdit: () {
                  if (moreController.isLogIn.value) {
                    Get.to(() => const EditProfileScreen());
                  } else {
                    Get.toNamed(AppRoutes.loginScreen);
                  }
                },
              ),

              /// Menu List
              Expanded(
                child: ListView(
                  children: [
                    // MoreMenuTile(
                    //   icon: TIconSvg.buildSvgPicture(src: TImages.password),
                    //   title: "Change password",
                    //   onTap: () {
                    //     if (moreController.isLogIn.value) {
                    //       Get.to(() => const ChangePasswordScreen());
                    //     } else {
                    //       Get.toNamed(AppRoutes.loginScreen);
                    //     }
                    //   },
                    // ),
                    moreController.isLogIn.value
                        ? MoreMenuTile(
                            icon:
                                TIconSvg.buildSvgPicture(src: TImages.password),
                            title: "Change password",
                            onTap: () {
                              Get.to(() => const ChangePasswordScreen());
                            },
                          )
                        : const SizedBox.shrink(),

                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16.0, vertical: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        spacing: 20,
                        children: [
                          TIconSvg.buildSvgPicture(src: TImages.notification),
                          Text("Notifications",
                              style: Theme.of(context)
                                  .textTheme
                                  .labelLarge!
                                  .copyWith(fontSize: 14)),
                          const Spacer(),
                          Transform.scale(
                            scale: .7,
                            alignment: Alignment.centerRight,
                            child: Obx(
                              () => Transform.scale(
                                scale: .7,
                                alignment: Alignment.centerRight,
                                child: CupertinoSwitch(
                                  value:
                                      moreController.notificationsEnabled.value,
                                  onChanged: (newValue) {
                                    moreController.notificationsEnabled.value =
                                        newValue;
                                  },
                                  activeTrackColor: TColors.primary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    MoreMenuTile(
                      icon: TIconSvg.buildSvgPicture(
                          src: TImages.termsConditions),
                      title: "Terms & conditions",
                      onTap: () {},
                    ),
                    MoreMenuTile(
                      icon:
                          TIconSvg.buildSvgPicture(src: TImages.privacyPolicy),
                      title: "Privacy policy",
                      onTap: () {},
                    ),
                    MoreMenuTile(
                      icon: TIconSvg.buildSvgPicture(src: TImages.about),
                      title: "About",
                      onTap: () {},
                    ),
                    MoreMenuTile(
                      icon: TIconSvg.buildSvgPicture(src: TImages.feedback),
                      title: "Feedback & Suggestions",
                      onTap: () {},
                    ),
                    moreController.isLogIn.value
                        ? MoreMenuTile(
                            icon: TIconSvg.buildSvgPicture(
                                src: TImages.deleteAccount),
                            title: "Delete Account",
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
                            icon: const Icon(Icons.logout, color: Colors.red),
                            title: "Sign out",
                            isDestructive: true,
                            onTap: () {
                              moreController.signOut();
                            },
                          )
                        : const SizedBox.shrink(),
                    // MoreMenuTile(
                    //     icon: const Icon(Icons.login),
                    //     title: "Sign In",
                    //     onTap: () {
                    //       Get.toNamed(AppRoutes.loginScreen);
                    //     },
                    //   ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class ProfileHeader extends StatelessWidget {
  final String name;
  final String imageUrl;
  final VoidCallback onEdit;

  const ProfileHeader({
    super.key,
    required this.name,
    required this.imageUrl,
    required this.onEdit,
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
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 16),
      decoration: const BoxDecoration(color: TColors.primary),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 52,
            backgroundImage: _getImageProvider(),
            onBackgroundImageError: (exception, stackTrace) {
              // Handle image loading error silently
              print("Error loading avatar: $exception");
            },
          ),
          const SizedBox(height: 12),
          Text(
            name,
            style: Theme.of(context)
                .textTheme
                .bodyLarge!
                .copyWith(color: TColors.white, fontSize: 16),
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: onEdit,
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
                    name.isNotEmpty && name != "Guest User"
                        ? 'Edit Profile'
                        : 'Login / Register',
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
