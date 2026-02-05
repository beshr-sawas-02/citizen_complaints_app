import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response, FormData, MultipartFile; // ✅ إخفاء كل الـ classes المتعارضة
import '../../utils/constants.dart';
import '../../utils/storage_service.dart';
import '../../utils/helpers.dart';
import '../../controllers/auth_controller.dart';

class ApiProvider {
  late Dio _dio;

  ApiProvider() {
    _dio = Dio(BaseOptions(
      baseUrl: AppConstants.baseUrl,
      connectTimeout: const Duration(milliseconds: AppConstants.connectionTimeout),
      receiveTimeout: const Duration(milliseconds: AppConstants.receiveTimeout),
      sendTimeout: const Duration(milliseconds: AppConstants.sendTimeout),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        // ✅ تحقق إذا المستخدم يسجل خروج - ألغِ الطلب
        if (_isLoggingOut()) {
          return handler.reject(
            DioException(
              requestOptions: options,
              type: DioExceptionType.cancel,
              error: 'User is logging out',
            ),
          );
        }

        // Add auth token if available
        final token = StorageService.getToken();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }

        print('REQUEST[${options.method}] => PATH: ${options.path}');
        print('REQUEST HEADERS: ${options.headers}');
        if (options.data != null) {
          print('REQUEST DATA: ${options.data}');
        }

        return handler.next(options);
      },
      onResponse: (response, handler) {
        print('RESPONSE[${response.statusCode}] => PATH: ${response.requestOptions.path}');
        print('RESPONSE DATA: ${response.data}');
        return handler.next(response);
      },
      onError: (error, handler) async {
        print('ERROR[${error.response?.statusCode}] => PATH: ${error.requestOptions.path}');
        print('ERROR MESSAGE: ${error.message}');
        print('ERROR DATA: ${error.response?.data}');

        // ✅ إذا كان المستخدم يسجل خروج، تجاهل الـ error
        if (_isLoggingOut()) {
          return handler.reject(error);
        }

        // Handle 401 Unauthorized - Token expired
        if (error.response?.statusCode == 401) {
          // ✅ تحقق إذا المستخدم مسجل دخول قبل محاولة تحديث الـ token
          if (!_isLoggedIn()) {
            return handler.reject(error);
          }

          final refreshed = await _refreshToken();
          if (refreshed) {
            // Retry the original request
            try {
              final response = await _retry(error.requestOptions);
              return handler.resolve(response);
            } catch (e) {
              return handler.next(error);
            }
          }
        }

        return handler.next(error);
      },
    ));
  }

  // ✅ دالة للتحقق من حالة تسجيل الخروج
  bool _isLoggingOut() {
    try {
      if (Get.isRegistered<AuthController>()) {
        return Get.find<AuthController>().isLoggingOut.value;
      }
    } catch (e) {
      // Controller غير موجود
    }
    return false;
  }

  // ✅ دالة للتحقق من حالة تسجيل الدخول
  bool _isLoggedIn() {
    try {
      if (Get.isRegistered<AuthController>()) {
        return Get.find<AuthController>().isLoggedIn.value;
      }
    } catch (e) {
      // Controller غير موجود
    }
    return false;
  }

  Dio get dio => _dio;

  // Refresh token
  Future<bool> _refreshToken() async {
    try {
      final refreshToken = StorageService.getRefreshToken();
      if (refreshToken == null) return false;

      final response = await Dio().post(
        '${AppConstants.baseUrl}${ApiEndpoints.refreshToken}',
        data: {'refreshToken': refreshToken},
      );

      if (response.statusCode == 200) {
        final accessToken = response.data['accessToken'];
        final newRefreshToken = response.data['refreshToken'];

        await StorageService.saveToken(accessToken);
        await StorageService.saveRefreshToken(newRefreshToken);

        return true;
      }
      return false;
    } catch (e) {
      await StorageService.clearAuthData();
      return false;
    }
  }

  // Retry request after token refresh
  Future<Response<dynamic>> _retry(RequestOptions requestOptions) async {
    final options = Options(
      method: requestOptions.method,
      headers: {
        ...requestOptions.headers,
        'Authorization': 'Bearer ${StorageService.getToken()}',
      },
    );

    return _dio.request<dynamic>(
      requestOptions.path,
      data: requestOptions.data,
      queryParameters: requestOptions.queryParameters,
      options: options,
    );
  }

  // GET request
  Future<Response> get(
      String path, {
        Map<String, dynamic>? queryParameters,
        Options? options,
      }) async {
    try {
      return await _dio.get(
        path,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // POST request
  Future<Response> post(
      String path, {
        dynamic data,
        Map<String, dynamic>? queryParameters,
        Options? options,
      }) async {
    try {
      return await _dio.post(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // PATCH request
  Future<Response> patch(
      String path, {
        dynamic data,
        Map<String, dynamic>? queryParameters,
        Options? options,
      }) async {
    try {
      return await _dio.patch(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // DELETE request
  Future<Response> delete(
      String path, {
        dynamic data,
        Map<String, dynamic>? queryParameters,
        Options? options,
      }) async {
    try {
      return await _dio.delete(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Upload file(s)
  Future<Response> uploadFiles(
      String path, {
        required List<String> filePaths,
        String fieldName = 'images',
        Map<String, dynamic>? additionalData,
      }) async {
    try {
      final formData = FormData();

      // Add files
      for (final filePath in filePaths) {
        formData.files.add(MapEntry(
          fieldName,
          await MultipartFile.fromFile(filePath),
        ));
      }

      // Add additional data if provided
      if (additionalData != null) {
        additionalData.forEach((key, value) {
          formData.fields.add(MapEntry(key, value.toString()));
        });
      }

      return await _dio.post(
        path,
        data: formData,
        options: Options(
          contentType: 'multipart/form-data',
        ),
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Upload single file
  Future<Response> uploadFile(
      String path, {
        required String filePath,
        String fieldName = 'image',
        Map<String, dynamic>? additionalData,
      }) async {
    try {
      final formData = FormData.fromMap({
        fieldName: await MultipartFile.fromFile(filePath),
        ...?additionalData,
      });

      return await _dio.post(
        path,
        data: formData,
        options: Options(
          contentType: 'multipart/form-data',
        ),
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Handle Dio errors
  ApiException _handleError(DioException error) {
    // ✅ إذا كان الطلب ملغي بسبب تسجيل الخروج، لا ترمي exception
    if (error.type == DioExceptionType.cancel) {
      throw ApiException(message: '', statusCode: null, isCancelled: true);
    }

    String message;
    int? statusCode = error.response?.statusCode;

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        message = 'انتهت مهلة الاتصال. يرجى التحقق من اتصالك بالإنترنت.';
        break;
      case DioExceptionType.connectionError:
        message = 'فشل الاتصال بالخادم. يرجى التحقق من اتصالك بالإنترنت.';
        break;
      case DioExceptionType.badResponse:
        message = _getMessageFromResponse(error.response);
        break;
      case DioExceptionType.cancel:
        message = 'تم إلغاء الطلب';
        break;
      default:
        message = 'حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى.';
    }

    return ApiException(message: message, statusCode: statusCode);
  }

  // Extract error message from response
  String _getMessageFromResponse(Response? response) {
    if (response?.data != null) {
      if (response!.data is Map) {
        return response.data['message'] ??
            response.data['error'] ??
            'حدث خطأ في الخادم';
      }
      if (response.data is String) {
        return response.data;
      }
    }

    switch (response?.statusCode) {
      case 400:
        return 'طلب غير صالح';
      case 401:
        return 'غير مصرح لك بالوصول. يرجى تسجيل الدخول مرة أخرى.';
      case 403:
        return 'ليس لديك صلاحية للوصول لهذا المورد';
      case 404:
        return 'المورد المطلوب غير موجود';
      case 409:
        return 'يوجد تعارض في البيانات';
      case 422:
        return 'البيانات المدخلة غير صحيحة';
      case 500:
        return 'حدث خطأ في الخادم. يرجى المحاولة لاحقاً.';
      default:
        return 'حدث خطأ غير متوقع';
    }
  }
}

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final bool isCancelled;

  ApiException({
    required this.message,
    this.statusCode,
    this.isCancelled = false,
  });

  @override
  String toString() => message;
}