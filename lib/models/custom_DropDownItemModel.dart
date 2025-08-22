// lib/models/dropdown_item_model.dart

class DropdownItemModel {
  final String? value;
  final String label;
  final String imagePath; // Can be asset or network

  DropdownItemModel({this.value, required this.label, required this.imagePath});
}
