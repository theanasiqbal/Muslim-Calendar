import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/commonControllers/navController.dart';
import '../../routes/app_routes.dart';

class BackHandler extends StatelessWidget {
  final Widget child;

  const BackHandler({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        final navController = Get.find<NavController>();
        navController.resetIndex();
        Get.offAllNamed(
            AppRoutes.navViews); // replace with your actual main route
        return false; // prevent default pop
      },
      child: child,
    );
  }
}
