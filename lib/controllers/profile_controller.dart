import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../utils/helpers.dart';

class ProfileController extends GetxController {
  final AuthController _authController = Get.find<AuthController>();

  // Edit Profile Controllers
  final fullNameController = TextEditingController();
  final phoneController = TextEditingController();

  // Change Password Controllers
  final oldPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  // Form Keys
  final editProfileFormKey = GlobalKey<FormState>();
  final changePasswordFormKey = GlobalKey<FormState>();

  // State
  final RxBool isLoading = false.obs;
  final RxBool showOldPassword = false.obs;
  final RxBool showNewPassword = false.obs;
  final RxBool showConfirmPassword = false.obs;

  @override
  void onInit() {
    super.onInit();
    _initEditProfileForm();
  }

  @override
  void onClose() {
    fullNameController.dispose();
    phoneController.dispose();
    oldPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }

  void _initEditProfileForm() {
    final user = _authController.currentUser.value;
    if (user != null) {
      fullNameController.text = user.fullName;
      phoneController.text = user.phone;
    }
  }

  // Toggle password visibility
  void toggleOldPassword() => showOldPassword.value = !showOldPassword.value;
  void toggleNewPassword() => showNewPassword.value = !showNewPassword.value;
  void toggleConfirmPassword() =>
      showConfirmPassword.value = !showConfirmPassword.value;

  // Update Profile
  Future<bool> updateProfile() async {
    if (!editProfileFormKey.currentState!.validate()) {
      return false;
    }

    final success = await _authController.updateProfile(
      fullName: fullNameController.text.trim(),
      phone: phoneController.text.trim(),
    );

    if (success) {
      Get.back();
    }

    return success;
  }

  // Change Password
  Future<bool> changePassword() async {
    if (!changePasswordFormKey.currentState!.validate()) {
      return false;
    }

    final success = await _authController.changePassword(
      oldPassword: oldPasswordController.text,
      newPassword: newPasswordController.text,
    );

    if (success) {
      _clearPasswordFields();
      Get.back();
    }

    return success;
  }

  void _clearPasswordFields() {
    oldPasswordController.clear();
    newPasswordController.clear();
    confirmPasswordController.clear();
  }

  // Upload Profile Image
  Future<void> uploadProfileImage(String filePath) async {
    await _authController.uploadProfileImage(filePath);
  }

  // Delete Profile Image
  Future<void> deleteProfileImage() async {
    final confirmed = await Helpers.showConfirmDialog(
      title: 'حذف الصورة',
      message: 'هل أنت متأكد من حذف الصورة الشخصية؟',
      confirmText: 'حذف',
    );

    if (confirmed) {
      await _authController.deleteProfileImage();
    }
  }

  // Validation
  String? validateFullName(String? value) {
    return Helpers.validateRequired(value, 'الاسم الكامل');
  }

  String? validatePhone(String? value) {
    return Helpers.validatePhone(value);
  }

  String? validateOldPassword(String? value) {
    return Helpers.validatePassword(value);
  }

  String? validateNewPassword(String? value) {
    return Helpers.validatePassword(value);
  }

  String? validateConfirmPassword(String? value) {
    return Helpers.validateConfirmPassword(value, newPasswordController.text);
  }
}