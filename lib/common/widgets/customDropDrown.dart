// lib/widgets/custom_dropdown_with_image.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../models/custom_DropDownItemModel.dart';
import 'TIconSvg.dart';

class CustomDropdownWithImage extends StatelessWidget {
  final RxString selectedValue;
  final List<DropdownItemModel> items;
  final String hintText;
  final void Function(String?) onChanged;

  const CustomDropdownWithImage({
    super.key,
    required this.selectedValue,
    required this.items,
    required this.hintText,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return DropdownButtonFormField<String>(
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.white,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Colors.white),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Colors.white),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        dropdownColor: Colors.white,
        hint: Text(hintText, style: Theme.of(context).textTheme.titleSmall,),
        value: selectedValue.value.isEmpty ? null : selectedValue.value,
        iconEnabledColor: Colors.black,
        style: const TextStyle(color: Colors.black),
        items: items.map((item) {
          return DropdownMenuItem<String>(
            value: item.label,
            child: Row(
              children: [
                if (item.imagePath.isNotEmpty) ...[
                  TIconSvg.buildSvgPicture(
                    src: item.imagePath,
                    height: 20,
                  ),
                  const SizedBox(width: 10),
                ],
                Text(item.label, style: Theme.of(context).textTheme.titleSmall),
              ],
            ),
          );
        }).toList(),
        onChanged: onChanged,
      );
    });
  }
}
