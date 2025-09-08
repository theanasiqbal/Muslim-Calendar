import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../controllers/features/more/moreController.dart';
import '../../../../utils/constants/colors.dart';

class DeleteAccountDialog extends StatelessWidget {
  const DeleteAccountDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final moreController = Get.find<MoreController>();

    return Dialog(
      backgroundColor: TColors.white,
      insetPadding: const EdgeInsets.all(20),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),

            // Title
            Text(
              "Delete Account",
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: TColors.primary,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),

            // Warning Message
            const Text(
              "Are you sure you want to delete your account? This action cannot be undone and all your data will be permanently removed.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.black87),
            ),
            const SizedBox(height: 16),

            // Action Buttons (side-by-side)
            Row(
              children: [
                // Cancel (no border)
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromRGBO(157, 157, 157, 1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      side: BorderSide.none,
                      shadowColor: Colors.transparent,
                    ).copyWith(
                      overlayColor:
                          MaterialStateProperty.all(Colors.transparent),
                      foregroundColor: MaterialStateProperty.all(Colors.white),
                    ),
                    onPressed: () => Get.back(),
                    child: const Text("Cancel"),
                  ),
                ),
                const SizedBox(width: 12),
                // Delete
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: TColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 9),
                    ),
                    onPressed: () async {
                      Get.back(); // close dialog first
                      await moreController.deleteAccount();
                    },
                    child: const Text("Yes, Delete"),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
