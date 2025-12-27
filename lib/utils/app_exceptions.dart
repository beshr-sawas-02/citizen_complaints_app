/// استثناءات التطبيق المخصصة

class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic details;

  AppException({
    required this.message,
    this.code,
    this.details,
  });

  @override
  String toString() => message;
}

/// استثناء الشبكة
class NetworkException extends AppException {
  NetworkException({
    super.message = 'لا يوجد اتصال بالإنترنت',
    super.code = 'NETWORK_ERROR',
    super.details,
  });
}

/// استثناء السيرفر
class ServerException extends AppException {
  final int? statusCode;

  ServerException({
    super.message = 'حدث خطأ في الخادم',
    super.code = 'SERVER_ERROR',
    super.details,
    this.statusCode,
  });
}

/// استثناء المصادقة
class AuthException extends AppException {
  AuthException({
    super.message = 'خطأ في المصادقة',
    super.code = 'AUTH_ERROR',
    super.details,
  });
}

/// استثناء انتهاء الجلسة
class SessionExpiredException extends AuthException {
  SessionExpiredException({
    super.message = 'انتهت صلاحية الجلسة، يرجى تسجيل الدخول مرة أخرى',
    super.code = 'SESSION_EXPIRED',
  });
}

/// استثناء التحقق
class ValidationException extends AppException {
  final Map<String, String>? errors;

  ValidationException({
    super.message = 'خطأ في البيانات المدخلة',
    super.code = 'VALIDATION_ERROR',
    super.details,
    this.errors,
  });
}

/// استثناء عدم العثور
class NotFoundException extends AppException {
  NotFoundException({
    super.message = 'العنصر غير موجود',
    super.code = 'NOT_FOUND',
    super.details,
  });
}

/// استثناء انتهاء المهلة
class TimeoutException extends AppException {
  TimeoutException({
    super.message = 'انتهت مهلة الاتصال',
    super.code = 'TIMEOUT',
    super.details,
  });
}

/// استثناء الصلاحيات
class PermissionException extends AppException {
  PermissionException({
    super.message = 'ليس لديك صلاحية لهذا الإجراء',
    super.code = 'PERMISSION_DENIED',
    super.details,
  });
}

/// استثناء رفع الملفات
class FileUploadException extends AppException {
  FileUploadException({
    super.message = 'فشل في رفع الملف',
    super.code = 'FILE_UPLOAD_ERROR',
    super.details,
  });
}

/// استثناء حجم الملف
class FileSizeException extends AppException {
  final int maxSize;
  final int actualSize;

  FileSizeException({
    super.message = 'حجم الملف كبير جداً',
    super.code = 'FILE_SIZE_ERROR',
    super.details,
    this.maxSize = 5 * 1024 * 1024,
    this.actualSize = 0,
  });
}

/// استثناء نوع الملف
class FileTypeException extends AppException {
  final String? fileType;
  final List<String>? allowedTypes;

  FileTypeException({
    super.message = 'نوع الملف غير مدعوم',
    super.code = 'FILE_TYPE_ERROR',
    super.details,
    this.fileType,
    this.allowedTypes,
  });
}

/// استثناء التخزين المحلي
class StorageException extends AppException {
  StorageException({
    super.message = 'خطأ في التخزين المحلي',
    super.code = 'STORAGE_ERROR',
    super.details,
  });
}

/// استثناء غير معروف
class UnknownException extends AppException {
  UnknownException({
    super.message = 'حدث خطأ غير متوقع',
    super.code = 'UNKNOWN_ERROR',
    super.details,
  });
}