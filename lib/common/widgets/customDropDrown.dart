// lib/widgets/custom_dropdown_with_image.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../models/custom_DropDownItemModel.dart';
import '../../utils/constants/colors.dart';
import 'TIconSvg.dart';

class CustomDropdownWithImage extends StatelessWidget {
  final RxString selectedValue;
  final List<DropdownItemModel> items;
  final String hintText;
  final Color color;
  final bool showFLag;
  final double fontSize;
  final void Function(String?) onChanged;

  const CustomDropdownWithImage({
    super.key,
    required this.selectedValue,
    required this.items,
    required this.hintText,
    required this.color,
    required this.onChanged,
    this.showFLag = true,
    this.fontSize = 16,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return DropdownButtonFormField<String>(
        isExpanded:
            true, // This ensures the dropdown button expands to fill available space
        decoration: InputDecoration(
          filled: true,
          fillColor: color,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(width: 1.5, color: TColors.primary),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: TColors.primary),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        dropdownColor: Colors.white,
        hint: Text(
          hintText,
          style: Theme.of(context).textTheme.titleSmall,
          overflow: TextOverflow.ellipsis,
        ),
        value: selectedValue.value.isEmpty ? null : selectedValue.value,
        iconEnabledColor: Colors.black,
        style: const TextStyle(color: Colors.black),
        items: items.map((item) {
          return DropdownMenuItem<String>(
            value: item.label,
            child: SizedBox(
              width: double.infinity, // Take all available width
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (item.imagePath.isNotEmpty) ...[
                    showFLag
                        ? TIconSvg.buildSvgPicture(
                            src: item.imagePath,
                            height: 20,
                          )
                        : const SizedBox.shrink(),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    // This makes the Text widget flexible
                    child: Text(
                      item.label,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall!
                          .copyWith(fontSize: fontSize),
                      maxLines: 1, // Ensure text stays on one line
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
        onChanged: onChanged,
      );
    });
  }
}
