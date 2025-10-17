import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../controllers/features/more/moreController.dart';
import '../../../utils/constants/colors.dart';
import '../../../common/widgets/custom_app_bar.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final moreController = Get.find<MoreController>();
  final TextEditingController nameController = TextEditingController();
  File? _avatarFile;

  @override
  void initState() {
    super.initState();
    nameController.text = moreController.userName.value;
  }

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile =
        await ImagePicker().pickImage(source: source, imageQuality: 80);
    if (pickedFile != null) {
      setState(() {
        _avatarFile = File(pickedFile.path);
      });
    }
  }

  void _showImagePickerSheet() {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: Text('chooseFromGallery'.tr),
              onTap: () async {
                Navigator.pop(context);
                await _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: Text('takePhoto'.tr),
              onTap: () async {
                Navigator.pop(context);
                await _pickImage(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _saveProfile() {
    if (nameController.text.trim().isEmpty) {
      Get.snackbar(
        'validationErrorTitle'.tr,
        'nameEmptyError'.tr,
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    moreController.updateProfile(
      name: nameController.text.trim(),
      avatarFile: _avatarFile,
    );
  }

  ImageProvider _buildAvatarImage() {
    // Priority order: newly selected file > locally saved file > network URL > placeholder

    if (_avatarFile != null) {
      // Newly selected image
      return FileImage(_avatarFile!);
    }

    final savedAvatar = moreController.userAvatar.value;

    if (savedAvatar.isNotEmpty) {
      // Check if it's a local file path
      if (savedAvatar.startsWith('/') || savedAvatar.contains('data/user')) {
        final localFile = File(savedAvatar);
        if (localFile.existsSync()) {
          return FileImage(localFile);
        }
      }

      // Check if it's a network URL (from login time)
      if (savedAvatar.startsWith('http://') ||
          savedAvatar.startsWith('https://')) {
        return NetworkImage(savedAvatar);
      }
    }

    // Fallback to placeholder
    return const AssetImage('assets/icon/placeholder_avatar.png');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'editProfileTitle'.tr,
        showLeading: true,
        showOtherIcons: false,
        onLeadingTap: () => Get.back(),
      ),
      body: Obx(() => Stack(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    /// Avatar with edit icon
                    Stack(
                      children: [
                        CircleAvatar(
                          radius: 55,
                          backgroundImage: _buildAvatarImage(),
                          onBackgroundImageError: (exception, stackTrace) {
                            // Handle image loading errors gracefully
                            print('Error loading avatar: $exception');
                          },
                        ),
                        Positioned(
                          bottom: 0,
                          right: 4,
                          child: GestureDetector(
                            onTap: moreController.isLoading.value
                                ? null
                                : _showImagePickerSheet,
                            child: CircleAvatar(
                              radius: 18,
                              backgroundColor: moreController.isLoading.value
                                  ? Colors.grey
                                  : TColors.primary,
                              child: const Icon(Icons.edit,
                                  size: 18, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    /// Name input
                    TextField(
                      controller: nameController,
                      enabled: !moreController.isLoading.value,
                      decoration: InputDecoration(
                        labelText: 'nameLabel'.tr,
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 30),

                    /// Save button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: moreController.isLoading.value
                              ? Colors.grey
                              : TColors.primary,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: moreController.isLoading.value
                            ? null
                            : _saveProfile,
                        child: moreController.isLoading.value
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      TColors.primary),
                                ),
                              )
                            : Text(
                                'saveButton'.tr,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          )),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }
}
