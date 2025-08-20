import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:marquee/marquee.dart';

import '../../utils/constants/colors.dart';
import '../../utils/device/device_utility.dart';
import '../../utils/local_storage/storage_utility.dart';
import 'TIconSvg.dart';
import 'customSnackbar.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showLeading;
  final bool showOtherIcons;
  final bool showDarkLogo;
  final int spacing;
  final Color bgColor;
  final VoidCallback? onViewTypeTap;
  const CustomAppBar({
    required this.title,
    this.showLeading = false,
    this.showOtherIcons = true,
    this.showDarkLogo = false,
    this.spacing = 2,
    this.bgColor = TColors.transparent,
    this.onViewTypeTap,
  });
  // Initialize the controllers
  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: bgColor,
      automaticallyImplyLeading: false,
      centerTitle: true,
      // leading: const Center(child: Text("1446")),
      title: Row(
        spacing: 10,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          showLeading
              ? InkWell(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: const Icon(Icons.arrow_back_outlined,
                      color: TColors.primary),
                )
              : const SizedBox.shrink(),
          Text(title,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(color: TColors.primary)),
          Spacer(
            flex: spacing,
          ),
          Align(
            alignment: Alignment.topCenter,
            child: Image.asset(
              showDarkLogo ? 'assets/splash_images/dark-AppLogo.png' : 'assets/splash_images/light-AppLogo-appBar.png' ,
              height: 34,
            ),
          ),
          const Spacer(),
          showOtherIcons
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  spacing: 8,
                  children: [
                    InkWell(
                      onTap: onViewTypeTap,
                      child: const Icon(
                        Icons.grid_on,
                        color: TColors.primary,
                        size: 24,
                      ),
                    ),
                    const Icon(
                      Icons.search,
                      color: TColors.primary,
                      size: 24,
                    ),
                    const Icon(
                      Icons.info_outline,
                      color: TColors.primary,
                      size: 24,
                    ),
                  ],
                )
              : const Expanded(flex: 2, child: SizedBox.shrink()),
        ],
      ),
    );
  }

  @override
  // TODO: implement preferredSize
  Size get preferredSize => Size.fromHeight(TDeviceUtils.getAppBarHeight());
}
