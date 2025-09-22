import 'package:flutter/material.dart';
import 'package:muslim_calendar/utils/constants/colors.dart';
import '../../utils/constants/image_strings.dart';

class HijriDateAdjustmentDialog extends StatefulWidget {
  final VoidCallback onContinueDefault;
  final Function(int) onCorrectNow;
  final bool showDropdownInitially; // <-- new

  const HijriDateAdjustmentDialog({
    Key? key,
    required this.onContinueDefault,
    required this.onCorrectNow,
    this.showDropdownInitially = false, // default is false
  }) : super(key: key);

  @override
  State<HijriDateAdjustmentDialog> createState() =>
      _HijriDateAdjustmentDialogState();
}

class _HijriDateAdjustmentDialogState extends State<HijriDateAdjustmentDialog> {
  late bool showDropdown;
  int selectedOffset = 0;
  final List<int> offsets = [-2, -1, 0, 1, 2];

  @override
  void initState() {
    super.initState();
    // Initialize from constructor parameter
    showDropdown = widget.showDropdownInitially;
  }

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
            if (!widget.showDropdownInitially) ...[
              // Logo + info text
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
                ),
              ),
              const SizedBox(height: 18),
            ] else ...[
              // Title only when dropdown initially
              const Text(
                "Adjust Hijri Calendar",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 18),
            ],
            if (!showDropdown && !widget.showDropdownInitially) ...[
              // Initial buttons (only if not starting in dropdown mode)
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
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
              // Dropdown always shown when:
              // 1. Correct Now clicked, OR
              // 2. showDropdownInitially = true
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

              if (widget.showDropdownInitially) ...[
                // Only Confirm button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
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
              ] else ...[
                // Back + Confirm (normal flow)
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            showDropdown = false;
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              const Color.fromRGBO(157, 157, 157, 1),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          side: BorderSide.none,
                          shadowColor: Colors.transparent,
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
              ]
            ],
          ],
        ),
      ),
    );
  }
}
