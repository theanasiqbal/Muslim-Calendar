/*import 'package:flutter/material.dart';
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
            // Image.asset(
            //   showDarkLogo
            //       ? 'assets/splash_images/dark-AppLogo.png'
            //       : 'assets/splash_images/light-AppLogo-appBar.png',
            //   height: 34,
            // ),
            Padding(
              padding: const EdgeInsets.only(bottom: 20), // pushes it up
              child: Image.asset(
                showDarkLogo
                    ? 'assets/splash_images/dark-AppLogo.png'
                    : 'assets/splash_images/light-AppLogo-appBar.png',
                height: 31,
              ),
            ),

            // Title text (centered but behind logo)
            Positioned(
              left: 30,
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
} */

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:muslim_calendar/controllers/commonControllers/search_controller.dart';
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
  final VoidCallback? onInfoTap;
  final VoidCallback? onSearchTap;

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
    this.onSearchTap,
  });

  @override
  Widget build(BuildContext context) {
    final ViewTypeController viewTypeController =
        Get.find<ViewTypeController>();
    final SearchControllerForEvents searchController =
        Get.put(SearchControllerForEvents());

    return Obx(() => AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          child: AppBar(
            backgroundColor: bgColor,
            automaticallyImplyLeading: false,
            centerTitle: !searchController.isSearchActive.value,
            title: searchController.isSearchActive.value
                ? _buildSearchBar(searchController)
                : _buildNormalAppBar(context, viewTypeController),
          ),
        ));
  }

  Widget _buildSearchBar(SearchControllerForEvents searchController) {
    return Container(
      height: 40,
      decoration: BoxDecoration(
        color: TColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: TColors.primary.withOpacity(0.3)),
      ),
      child: TextField(
        controller: searchController.textController,
        autofocus: true,
        onChanged: searchController.onSearchChanged,
        onSubmitted: (value) {
          if (value.isNotEmpty) {
            Get.toNamed('/search-results');
          }
        },
        decoration: InputDecoration(
          hintText: 'Search events...',
          hintStyle: TextStyle(
            color: TColors.darkerGrey.withOpacity(0.7),
            fontSize: 16,
            fontFamily: 'PublicSans',
          ),
          prefixIcon: const Icon(
            Icons.search,
            color: TColors.primary,
            size: 20,
          ),
          suffixIcon: IconButton(
            icon: const Icon(
              Icons.close,
              color: TColors.primary,
              size: 20,
            ),
            onPressed: () {
              searchController.clearSearch();
              searchController.toggleSearch();
            },
          ),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        ),
        style: const TextStyle(
          color: TColors.textPrimary,
          fontSize: 16,
          fontFamily: 'PublicSans',
        ),
      ),
    );
  }

  Widget _buildNormalAppBar(
      BuildContext context, ViewTypeController viewTypeController) {
    return SizedBox(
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
          Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Image.asset(
              showDarkLogo
                  ? 'assets/splash_images/dark-AppLogo.png'
                  : 'assets/splash_images/light-AppLogo-appBar.png',
              height: 31,
            ),
          ),

          // Title text (centered but behind logo)
          Positioned(
            left: 30,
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
                  InkWell(
                    onTap: () {
                      final SearchControllerForEvents searchController =
                          Get.find<SearchControllerForEvents>();
                      searchController.toggleSearch();
                      // Navigate to search results immediately when search is activated
                      if (searchController.isSearchActive.value) {
                        Get.toNamed('/search-results');
                      }
                    },
                    child: const Icon(
                      Icons.search,
                      color: TColors.primary,
                      size: 24,
                    ),
                  ),
                if (showOtherIcons) const SizedBox(width: 8),
                if (showOtherIcons)
                  InkWell(
                    onTap: onInfoTap,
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
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(TDeviceUtils.getAppBarHeight());
}
