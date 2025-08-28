import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

import '../../controllers/commonControllers/ViewTypeController.dart';
import '../../utils/constants/colors.dart';
import '../../utils/device/device_utility.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showSearch;
  final bool showLeading;
  final bool showOtherIcons;
  final bool showDarkLogo;
  final Color bgColor;
  final VoidCallback? onViewTypeTap;
  final VoidCallback? onLeadingTap;
  final VoidCallback? onInfoTap; // Add this parameter

  CustomAppBar({
    required this.title,
    this.showLeading = false,
    this.showSearch = false,
    this.showOtherIcons = true,
    this.showDarkLogo = false,
    this.bgColor = TColors.transparent,
    this.onViewTypeTap,
    this.onLeadingTap,
    this.onInfoTap,
  });

  @override
  Widget build(BuildContext context) {
    final ViewTypeController viewTypeController =
        Get.find<ViewTypeController>();
    return AppBar(
      backgroundColor: bgColor,
      automaticallyImplyLeading: false,
      centerTitle: true,
      title: SizedBox(
        width: double.infinity,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Leading icon (left aligned)
            Positioned(
              left: 0,
              child: showLeading
                  ? InkWell(
                      onTap: onLeadingTap ?? Get.back,
                      child: const Icon(
                        Icons.arrow_back_outlined,
                        color: TColors.primary,
                      ),
                    )
                  : const SizedBox(width: 24),
            ),

            // Centered logo
            Image.asset(
              showDarkLogo
                  ? 'assets/splash_images/dark-AppLogo.png'
                  : 'assets/splash_images/light-AppLogo-appBar.png',
              height: 34,
            ),
            // Padding(
            //   padding: const EdgeInsets.only(bottom: 20), // pushes it up
            //   child: Image.asset(
            //     showDarkLogo
            //         ? 'assets/splash_images/dark-AppLogo.png'
            //         : 'assets/splash_images/light-AppLogo-appBar.png',
            //     height: 34,
            //   ),
            // ),

            // Title text (centered but behind logo)
            Positioned(
              left: 40,
              child: showLeading
                  ? Text(
                      title,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(color: TColors.primary),
                    )
                  : const SizedBox(width: 24),
            ),

            // Action icons (right aligned)
            Positioned(
              right: 0,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (showOtherIcons)
                    InkWell(
                      onTap: onViewTypeTap,
                      child: Obx(() => SvgPicture.asset(
                            viewTypeController.getCurrentSvgIcon(),
                            width: 20,
                            height: 20,
                            colorFilter: const ColorFilter.mode(
                              TColors.primary,
                              BlendMode.srcIn,
                            ),
                          )),
                    ),
                  if (showSearch) const SizedBox(width: 8),
                  if (showSearch)
                    const Icon(
                      Icons.search,
                      color: TColors.primary,
                      size: 24,
                    ),
                  if (showOtherIcons) const SizedBox(width: 8),
                  // if (showOtherIcons)
                  //   const Icon(
                  //     Icons.info_outline,
                  //     color: TColors.primary,
                  //     size: 24,
                  //   ),
                  if (showOtherIcons)
                    InkWell(
                      onTap: onInfoTap, // Use the callback instead of null
                      child: const Icon(
                        Icons.info_outline,
                        color: TColors.primary,
                        size: 24,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(TDeviceUtils.getAppBarHeight());
}
