import 'package:flutter/material.dart';
import 'package:muslim_calendar/utils/constants/colors.dart';
import '../../utils/constants/image_strings.dart';

class HijriDateAdjustmentDialog extends StatefulWidget {
  final VoidCallback onContinueDefault;
  final Function(int) onCorrectNow;

  const HijriDateAdjustmentDialog({
    Key? key,
    required this.onContinueDefault,
    required this.onCorrectNow,
  }) : super(key: key);

  @override
  State<HijriDateAdjustmentDialog> createState() =>
      _HijriDateAdjustmentDialogState();
}

class _HijriDateAdjustmentDialogState extends State<HijriDateAdjustmentDialog> {
  bool showDropdown = false;
  int selectedOffset = 0;
  final List<int> offsets = [-2, -1, 0, 1, 2];

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      child: Container(
        width: 337,
        padding: const EdgeInsets.symmetric(horizontal: 27, vertical: 36),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Top Icon
            Image.asset(
              TImages.lightAppLogo,
              height: 56,
            ),
            const SizedBox(height: 9),

            const Text(
              "Hijri dates can differ by country.\nIf your region follows a different moon sighting than Saudi Arabia, you can adjust the calendar here",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color.fromRGBO(148, 151, 158, 1),
                fontSize: 12,
                height: 1.1,
                letterSpacing: 0,
              ),
            ),
            const SizedBox(height: 18),

            if (!showDropdown) ...[
              // Initial Buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        // Close dialog first, then call the default handler
                        Navigator.of(context).pop();
                        widget.onContinueDefault();
                      },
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
                        foregroundColor:
                            MaterialStateProperty.all(Colors.white),
                      ),
                      child: const Text(
                        "Continue with Default",
                        style: TextStyle(color: Colors.white, fontSize: 10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          showDropdown = true;
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: TColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 9),
                      ),
                      child: const Text(
                        "Correct Now",
                        style: TextStyle(color: Colors.white, fontSize: 10),
                      ),
                    ),
                  ),
                ],
              ),
            ] else ...[
              // Show dropdown + confirm
              DropdownButtonFormField<int>(
                value: selectedOffset,
                items: offsets.map((offset) {
                  return DropdownMenuItem<int>(
                    value: offset,
                    child: Text(
                      offset == 0
                          ? "0 (Default)"
                          : offset > 0
                              ? "+$offset day${offset > 1 ? 's' : ''}"
                              : "$offset day${offset < -1 ? 's' : ''}",
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedOffset = value!;
                  });
                },
                decoration: InputDecoration(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          showDropdown = false; // go back
                        });
                      },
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
                        foregroundColor:
                            MaterialStateProperty.all(Colors.white),
                      ),
                      child: const Text(
                        "Back",
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.8),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        // Close dialog first, then call the correct now handler with selected offset
                        Navigator.of(context).pop();
                        widget.onCorrectNow(selectedOffset);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: TColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 9),
                      ),
                      child: const Text(
                        "Confirm",
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.8),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
