import '../models/user_model.dart';
import '../providers/api_provider.dart';
import '../../utils/constants.dart';
import '../../utils/storage_service.dart';

class AuthRepository {
  final ApiProvider _apiProvider;

  AuthRepository(this._apiProvider);

  // Login
  Future<AuthResponse> login({
    required String rationalId,
    required String password,
  }) async {
    final response = await _apiProvider.post(
      ApiEndpoints.login,
      data: {
        'rationalId': rationalId,
        'password': password,
      },
    );

    final authResponse = AuthResponse.fromJson(response.data);

    // Save tokens and user data
    await StorageService.saveToken(authResponse.accessToken);
    await StorageService.saveRefreshToken(authResponse.refreshToken);
    await StorageService.saveUser(authResponse.user);
    await StorageService.setLoggedIn(true);

    return authResponse;
  }

  // Register
  Future<AuthResponse> register({
    required String rationalId,
    required String fullName,
    required String phone,
    required String password,
  }) async {
    final response = await _apiProvider.post(
      ApiEndpoints.register,
      data: {
        'rationalId': rationalId,
        'fullName': fullName,
        'phone': phone,
        'password': password,
        'userType': 'citizen',
      },
    );

    final authResponse = AuthResponse.fromJson(response.data);

    // Save tokens and user data
    await StorageService.saveToken(authResponse.accessToken);
    await StorageService.saveRefreshToken(authResponse.refreshToken);
    await StorageService.saveUser(authResponse.user);
    await StorageService.setLoggedIn(true);

    return authResponse;
  }

  // Refresh Token
  Future<AuthResponse> refreshToken() async {
    final refreshToken = StorageService.getRefreshToken();
    if (refreshToken == null) {
      throw Exception('No refresh token available');
    }

    final response = await _apiProvider.post(
      ApiEndpoints.refreshToken,
      data: {'refreshToken': refreshToken},
    );

    final authResponse = AuthResponse.fromJson(response.data);

    // Update tokens
    await StorageService.saveToken(authResponse.accessToken);
    await StorageService.saveRefreshToken(authResponse.refreshToken);

    return authResponse;
  }

  // Get Current User Profile
  Future<UserModel> getCurrentUser() async {
    final response = await _apiProvider.get(ApiEndpoints.me);
    return UserModel.fromJson(response.data);
  }

  // Update Current User
  Future<UserModel> updateCurrentUser({
    String? fullName,
    String? phone,
  }) async {
    final data = <String, dynamic>{};
    if (fullName != null) data['fullName'] = fullName;
    if (phone != null) data['phone'] = phone;

    final response = await _apiProvider.patch(
      ApiEndpoints.updateCurrentUser,
      data: data,
    );

    final user = UserModel.fromJson(response.data);
    await StorageService.saveUser(user);

    return user;
  }

  // Change Password
  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    await _apiProvider.patch(
      ApiEndpoints.changePassword,
      data: {
        'oldPassword': oldPassword,
        'newPassword': newPassword,
      },
    );
  }

  // Upload Profile Image
  Future<UserModel> uploadProfileImage(String filePath) async {
    final response = await _apiProvider.uploadFile(
      ApiEndpoints.uploadProfileImage,
      filePath: filePath,
      fieldName: 'image',
    );

    final user = UserModel.fromJson(response.data);
    await StorageService.saveUser(user);

    return user;
  }

  // Delete Profile Image
  Future<UserModel> deleteProfileImage() async {
    final response = await _apiProvider.delete(ApiEndpoints.deleteProfileImage);

    final user = UserModel.fromJson(response.data);
    await StorageService.saveUser(user);

    return user;
  }

  // Logout
  Future<void> logout() async {
    await StorageService.clearAuthData();
  }

  // Check if logged in
  bool isLoggedIn() {
    return StorageService.isLoggedIn() && StorageService.getToken() != null;
  }

  // Get stored user
  UserModel? getStoredUser() {
    return StorageService.getUser();
  }
}