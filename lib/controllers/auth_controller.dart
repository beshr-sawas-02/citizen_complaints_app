import 'package:get/get.dart';
import '../data/models/user_model.dart';
import '../data/repositories/auth_repository.dart';
import '../data/providers/api_provider.dart';
import '../utils/helpers.dart';
import '../utils/storage_service.dart';
import '../routes/app_routes.dart';

class AuthController extends GetxController {
  late final AuthRepository _authRepository;

  final Rx<UserModel?> currentUser = Rx<UserModel?>(null);
  final RxBool isLoading = false.obs;
  final RxBool isLoggedIn = false.obs;

  @override
  void onInit() {
    super.onInit();
    _authRepository = AuthRepository(Get.find<ApiProvider>());
    _checkLoginStatus();
  }

  void _checkLoginStatus() {
    isLoggedIn.value = _authRepository.isLoggedIn();
    if (isLoggedIn.value) {
      currentUser.value = _authRepository.getStoredUser();
    }
  }

  // Login
  Future<bool> login({
    required String rationalId,
    required String password,
  }) async {
    try {
      isLoading.value = true;

      final response = await _authRepository.login(
        rationalId: rationalId,
        password: password,
      );

      currentUser.value = response.user;
      isLoggedIn.value = true;

      Helpers.showSuccessSnackbar('تم تسجيل الدخول بنجاح');
      return true;
    } catch (e) {
      Helpers.showErrorSnackbar(e.toString());
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Register
  Future<bool> register({
    required String rationalId,
    required String fullName,
    required String phone,
    required String password,
  }) async {
    try {
      isLoading.value = true;

      final response = await _authRepository.register(
        rationalId: rationalId,
        fullName: fullName,
        phone: phone,
        password: password,
      );

      currentUser.value = response.user;
      isLoggedIn.value = true;

      Helpers.showSuccessSnackbar('تم إنشاء الحساب بنجاح');
      return true;
    } catch (e) {
      Helpers.showErrorSnackbar(e.toString());
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Refresh User Data
  Future<void> refreshUserData() async {
    try {
      final user = await _authRepository.getCurrentUser();
      currentUser.value = user;
      await StorageService.saveUser(user);
    } catch (e) {
      print('Error refreshing user data: $e');
    }
  }

  // Update Profile
  Future<bool> updateProfile({
    String? fullName,
    String? phone,
  }) async {
    try {
      isLoading.value = true;

      final user = await _authRepository.updateCurrentUser(
        fullName: fullName,
        phone: phone,
      );

      currentUser.value = user;

      Helpers.showSuccessSnackbar('تم تحديث البيانات بنجاح');
      return true;
    } catch (e) {
      Helpers.showErrorSnackbar(e.toString());
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Change Password
  Future<bool> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      isLoading.value = true;

      await _authRepository.changePassword(
        oldPassword: oldPassword,
        newPassword: newPassword,
      );

      Helpers.showSuccessSnackbar('تم تغيير كلمة المرور بنجاح');
      return true;
    } catch (e) {
      Helpers.showErrorSnackbar(e.toString());
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Upload Profile Image
  Future<bool> uploadProfileImage(String filePath) async {
    try {
      isLoading.value = true;

      final user = await _authRepository.uploadProfileImage(filePath);
      currentUser.value = user;

      Helpers.showSuccessSnackbar('تم تحديث الصورة الشخصية بنجاح');
      return true;
    } catch (e) {
      Helpers.showErrorSnackbar(e.toString());
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Delete Profile Image
  Future<bool> deleteProfileImage() async {
    try {
      isLoading.value = true;

      final user = await _authRepository.deleteProfileImage();
      currentUser.value = user;

      Helpers.showSuccessSnackbar('تم حذف الصورة الشخصية بنجاح');
      return true;
    } catch (e) {
      Helpers.showErrorSnackbar(e.toString());
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      final confirmed = await Helpers.showConfirmDialog(
        title: 'تسجيل الخروج',
        message: 'هل أنت متأكد من رغبتك في تسجيل الخروج؟',
        confirmText: 'تسجيل الخروج',
      );

      if (!confirmed) return;

      Helpers.showLoading(message: 'جاري تسجيل الخروج...');

      await _authRepository.logout();
      currentUser.value = null;
      isLoggedIn.value = false;

      Helpers.hideLoading();

      Get.offAllNamed(AppRoutes.login);
    } catch (e) {
      Helpers.hideLoading();
      Helpers.showErrorSnackbar(e.toString());
    }
  }

  // Get User Display Name
  String get displayName => currentUser.value?.fullName ?? 'مستخدم';

  // Get User Initials
  String get initials => Helpers.getInitials(displayName);

  // Get Profile Image URL
  String? get profileImageUrl => currentUser.value?.profileImageUrl;
}