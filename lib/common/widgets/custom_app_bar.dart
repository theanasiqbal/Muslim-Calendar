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
  final VoidCallback? onViewTypeTap;
  const CustomAppBar(
      {required this.title, this.showLeading = false, this.onViewTypeTap});
  // Initialize the controllers
  @override
  Widget build(BuildContext context) {
    return AppBar(
      // backgroundColor: TColors.,
      automaticallyImplyLeading: false,
      centerTitle: true,
      // leading: const Center(child: Text("1446")),
      title: Column(
        children: [
          Image.asset(
            'assets/splash_images/light-AppLogo-appBar.png',
            height: 32,
          ),
          Row(
            spacing: 10,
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
              const Spacer(),
              InkWell(
                onTap: onViewTypeTap,
                child: const Icon(
                  Icons.grid_on,
                  color: TColors.primary,
                ),
              ),
              const Icon(
                Icons.search,
                color: TColors.primary,
              ),
              const Icon(
                Icons.info_outline,
                color: TColors.primary,
              ),
            ],
          )
        ],
      ),
    );
  }

  @override
  // TODO: implement preferredSize
  Size get preferredSize => Size.fromHeight(TDeviceUtils.getAppBarHeight());
}
