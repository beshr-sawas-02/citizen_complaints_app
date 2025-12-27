import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'constants.dart';
import 'helpers.dart';

class ImageService {
  ImageService._();

  static final ImagePicker _picker = ImagePicker();

  // Pick single image from gallery
  static Future<File?> pickImageFromGallery({
    int maxWidth = 1080,
    int maxHeight = 1080,
    int quality = 85,
    bool crop = false,
  }) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: maxWidth.toDouble(),
        maxHeight: maxHeight.toDouble(),
        imageQuality: quality,
      );

      if (image == null) return null;

      File file = File(image.path);

      // Check file size
      final fileSize = await file.length();
      if (fileSize > AppConstants.maxImageSize) {
        Helpers.showErrorSnackbar('حجم الصورة يجب أن يكون أقل من 5 ميجابايت');
        return null;
      }

      // Crop if needed
      if (crop) {
        file = await _cropImage(file) ?? file;
      }

      return file;
    } catch (e) {
      Helpers.showErrorSnackbar('فشل في اختيار الصورة');
      return null;
    }
  }

  // Pick single image from camera
  static Future<File?> pickImageFromCamera({
    int maxWidth = 1080,
    int maxHeight = 1080,
    int quality = 85,
    bool crop = false,
  }) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: maxWidth.toDouble(),
        maxHeight: maxHeight.toDouble(),
        imageQuality: quality,
        preferredCameraDevice: CameraDevice.rear,
      );

      if (image == null) return null;

      File file = File(image.path);

      // Check file size
      final fileSize = await file.length();
      if (fileSize > AppConstants.maxImageSize) {
        Helpers.showErrorSnackbar('حجم الصورة يجب أن يكون أقل من 5 ميجابايت');
        return null;
      }

      // Crop if needed
      if (crop) {
        file = await _cropImage(file) ?? file;
      }

      return file;
    } catch (e) {
      Helpers.showErrorSnackbar('فشل في التقاط الصورة');
      return null;
    }
  }

  // Pick multiple images from gallery
  static Future<List<File>> pickMultipleImages({
    int maxImages = 5,
    int maxWidth = 1080,
    int maxHeight = 1080,
    int quality = 85,
  }) async {
    try {
      final List<XFile> images = await _picker.pickMultiImage(
        maxWidth: maxWidth.toDouble(),
        maxHeight: maxHeight.toDouble(),
        imageQuality: quality,
      );

      if (images.isEmpty) return [];

      // Limit number of images
      final limitedImages = images.take(maxImages).toList();

      List<File> files = [];
      for (final image in limitedImages) {
        final file = File(image.path);
        final fileSize = await file.length();

        if (fileSize <= AppConstants.maxImageSize) {
          files.add(file);
        }
      }

      if (files.length < limitedImages.length) {
        Helpers.showWarningSnackbar('تم تجاهل بعض الصور لتجاوزها الحجم المسموح');
      }

      return files;
    } catch (e) {
      Helpers.showErrorSnackbar('فشل في اختيار الصور');
      return [];
    }
  }

  // Crop image
  static Future<File?> _cropImage(File file) async {
    try {
      final croppedFile = await ImageCropper().cropImage(
        sourcePath: file.path,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'قص الصورة',
            toolbarColor: AppColors.navy,
            toolbarWidgetColor: AppColors.white,
            initAspectRatio: CropAspectRatioPreset.original,
            lockAspectRatio: false,
            activeControlsWidgetColor: AppColors.navy,
          ),
          IOSUiSettings(
            title: 'قص الصورة',
            cancelButtonTitle: 'إلغاء',
            doneButtonTitle: 'تم',
          ),
        ],
      );

      if (croppedFile != null) {
        return File(croppedFile.path);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // ✅ Show image source picker - FIXED VERSION
  static Future<File?> showImageSourcePicker({
    required BuildContext context,
    bool crop = false,
  }) async {
    // الخطوة 1: عرض القائمة وانتظار اختيار المصدر
    final String? source = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'اختر مصدر الصورة',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2D3436),
                  ),
                ),
                const SizedBox(height: 20),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2D3436).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.photo_library_rounded, color: Color(0xFF2D3436)),
                  ),
                  title: const Text(
                    'المعرض',
                    style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'اختر صورة من معرض الصور',
                    style: TextStyle(fontFamily: 'Cairo', fontSize: 12),
                  ),
                  onTap: () => Navigator.pop(context, 'gallery'),
                ),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2D3436).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.camera_alt_rounded, color: Color(0xFF2D3436)),
                  ),
                  title: const Text(
                    'الكاميرا',
                    style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'التقط صورة جديدة',
                    style: TextStyle(fontFamily: 'Cairo', fontSize: 12),
                  ),
                  onTap: () => Navigator.pop(context, 'camera'),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        );
      },
    );

    // الخطوة 2: إذا لم يختر شيء، ارجع null
    if (source == null) return null;

    // الخطوة 3: بعد إغلاق القائمة، اختر الصورة حسب المصدر
    if (source == 'gallery') {
      return await pickImageFromGallery(crop: crop);
    } else if (source == 'camera') {
      return await pickImageFromCamera(crop: crop);
    }

    return null;
  }

  // Check if file is valid image
  static bool isValidImage(String path) {
    final extension = Helpers.getFileExtension(path);
    return AppConstants.allowedImageTypes.contains(extension);
  }
}