import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../data/models/category_model.dart';
import '../data/repositories/complaint_repository.dart';
import '../data/repositories/category_repository.dart';
import '../data/providers/api_provider.dart';
import '../utils/helpers.dart';
import '../utils/constants.dart';

class CreateComplaintController extends GetxController {
  late final ComplaintRepository _complaintRepository;
  late final CategoryRepository _categoryRepository;

  // Form controllers
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final locationController = TextEditingController();

  // Form key
  final formKey = GlobalKey<FormState>();

  // State
  final RxBool isLoading = false.obs;
  final RxBool isLoadingCategories = false.obs;
  final RxBool isSubmitting = false.obs;

  // Categories
  final RxList<CategoryModel> categories = <CategoryModel>[].obs;
  final Rx<CategoryModel?> selectedCategory = Rx<CategoryModel?>(null);

  // Priority
  final RxString selectedPriority = 'medium'.obs;

  // Images
  final RxList<File> selectedImages = <File>[].obs;

  // Location
  final Rxn<double> selectedLat = Rxn<double>();
  final Rxn<double> selectedLng = Rxn<double>();
  final RxString locationText = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _complaintRepository = ComplaintRepository(Get.find<ApiProvider>());
    _categoryRepository = CategoryRepository(Get.find<ApiProvider>());
    loadCategories();
  }

  @override
  void onClose() {
    titleController.dispose();
    descriptionController.dispose();
    locationController.dispose();
    super.onClose();
  }

  Future<void> loadCategories() async {
    try {
      isLoadingCategories.value = true;
      categories.value = await _categoryRepository.getCategoriesList();
    } catch (e) {
      Helpers.showErrorSnackbar('فشل في تحميل التصنيفات');
    } finally {
      isLoadingCategories.value = false;
    }
  }

  void setCategory(CategoryModel? category) {
    selectedCategory.value = category;
  }

  void setPriority(String priority) {
    selectedPriority.value = priority;
  }

  void addImage(File image) {
    if (selectedImages.length < AppConstants.maxImagesCount) {
      selectedImages.add(image);
    } else {
      Helpers.showWarningSnackbar(
        'الحد الأقصى للصور هو ${AppConstants.maxImagesCount}',
      );
    }
  }

  void addImages(List<File> images) {
    final remaining = AppConstants.maxImagesCount - selectedImages.length;
    if (remaining > 0) {
      selectedImages.addAll(images.take(remaining));
    }
    if (images.length > remaining) {
      Helpers.showWarningSnackbar(
        'تم إضافة $remaining صور فقط (الحد الأقصى ${AppConstants.maxImagesCount})',
      );
    }
  }

  void removeImage(int index) {
    if (index >= 0 && index < selectedImages.length) {
      selectedImages.removeAt(index);
    }
  }

  void setLocation(double lat, double lng, String address) {
    selectedLat.value = lat;
    selectedLng.value = lng;
    locationController.text = address;
    locationText.value = address;
  }

  void clearLocation() {
    selectedLat.value = null;
    selectedLng.value = null;
    locationController.clear();
    locationText.value = '';
  }

  Future<bool> submitComplaint() async {
    if (!formKey.currentState!.validate()) {
      return false;
    }

    try {
      isSubmitting.value = true;

      // Create complaint
      final complaint = await _complaintRepository.createComplaint(
        title: titleController.text.trim(),
        description: descriptionController.text.trim(),
        categoryId: selectedCategory.value?.id,
        location: locationController.text.trim().isNotEmpty
            ? locationController.text.trim()
            : null,
        priority: selectedPriority.value,
      );

      // Upload images if any
      if (selectedImages.isNotEmpty) {
        await _complaintRepository.uploadImages(
          complaintId: complaint.id,
          filePaths: selectedImages.map((f) => f.path).toList(),
        );
      }

      Helpers.showSuccessSnackbar('تم إرسال الشكوى بنجاح');

      // Clear form
      _clearForm();

      return true;
    } catch (e) {
      Helpers.showErrorSnackbar(e.toString());
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  void _clearForm() {
    titleController.clear();
    descriptionController.clear();
    locationController.clear();
    selectedCategory.value = null;
    selectedPriority.value = 'medium';
    selectedImages.clear();
    selectedLat.value = null;
    selectedLng.value = null;
    locationText.value = '';
  }

  // Validation
  String? validateTitle(String? value) {
    return Helpers.validateRequired(value, 'عنوان الشكوى');
  }

  String? validateDescription(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'وصف الشكوى مطلوب';
    }
    if (value.trim().length < 10) {
      return 'الوصف يجب أن يكون 10 أحرف على الأقل';
    }
    return null;
  }

  // Priority options
  List<Map<String, String>> get priorityOptions => [
    {'value': 'low', 'label': 'منخفضة'},
    {'value': 'medium', 'label': 'متوسطة'},
    {'value': 'high', 'label': 'عالية'},
    {'value': 'urgent', 'label': 'عاجلة'},
  ];
}