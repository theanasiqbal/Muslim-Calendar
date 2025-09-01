import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:muslim_calendar/common/widgets/TIconSvg.dart';
import 'package:muslim_calendar/common/widgets/custom_app_bar.dart';
import 'package:muslim_calendar/routes/app_routes.dart';
import 'package:muslim_calendar/utils/constants/colors.dart';
import 'package:muslim_calendar/utils/constants/image_strings.dart';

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
        // spacing: 3,
        bgColor: TColors.primary,
        showDarkLogo: true,
      ),
      body: Obx(
        () {
          return Column(
            children: [
              /// Profile Header
              ProfileHeader(
                name: "Abid Rashid Lone",
                imageUrl:
                    "https://www.thecherrytree.in/wp-content/uploads/2016/05/Abid-Rashid-Lone-Profile-www.thecherrytree.in_-1-2.jpg",
                onEdit: () {
                  // Navigate to edit profile
                },
              ),

              /// Menu List
              Expanded(
                child: ListView(
                  children: [
                    MoreMenuTile(
                      icon: TIconSvg.buildSvgPicture(src: TImages.password),
                      title: "Change password",
                      onTap: () {},
                    ),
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
                            onTap: () {},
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
                        : MoreMenuTile(
                            icon:  const Icon(Icons.login),
                            title: "Sign In",
                            onTap: () {
                              Get.toNamed(AppRoutes.loginScreen);
                            },
                          ),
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
            backgroundImage: NetworkImage(imageUrl),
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
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Edit Profile',
                    style: TextStyle(color: TColors.white),
                  ),
                  Icon(Icons.keyboard_arrow_right, color: TColors.white),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
