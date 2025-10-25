// lib/widgets/custom_dropdown_with_image.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../models/custom_DropDownItemModel.dart';
import '../../utils/constants/colors.dart';
import 'TIconSvg.dart';

class CustomDropdownWithImage extends StatelessWidget {
  final String? id;
  final RxString selectedValue;
  final List<DropdownItemModel> items;
  final String hintText;
  final Color color;
  final bool showFLag;
  final double fontSize;
  final void Function(String?) onChanged;
  final String? Function(String?)? validator; // <-- added validator

  const CustomDropdownWithImage({
    super.key,
    this.id,
    required this.selectedValue,
    required this.items,
    required this.hintText,
    required this.color,
    required this.onChanged, // Change this line
    this.showFLag = true,
    this.fontSize = 16,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return DropdownButtonFormField<String>(
        key: Key(id ?? 'dropdown_${DateTime.now().millisecondsSinceEpoch}'),
        isExpanded: true,
        decoration: InputDecoration(
          // hintStyle: const TextStyle(
          //   color: TColors.textHintColor,
          //   fontWeight: FontWeight.w400,
          //   fontFamily: 'PublicSans',
          // ),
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
          style: const TextStyle(
            color: TColors.textHintColor,
            fontWeight: FontWeight.w400,
            fontFamily: 'PublicSans',
          ),
          overflow: TextOverflow.ellipsis,
        ),
        value: selectedValue.value.isEmpty ? null : selectedValue.value,
        iconEnabledColor: Colors.black,
        style: const TextStyle(color: Colors.black),
        items: items.map((item) {
          return DropdownMenuItem<String>(
            value: item.label,
            child: SizedBox(
              width: double.infinity,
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
                    child: Text(
                      item.label.tr,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall!
                          .copyWith(fontSize: fontSize),
                      maxLines: 1,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
        onChanged: onChanged,
        validator: validator,
      );
    });
  }
}
