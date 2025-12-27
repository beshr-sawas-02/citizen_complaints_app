class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'شكاوى المواطنين';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'تطبيق لإدارة شكاوى المواطنين';

  // API Configuration
  static const String baseUrl = 'https://complaints-app-swart.vercel.app';
  static const String uploadsUrl = 'https://complaints-app-swart.vercel.app/uploads';

  // Map Configuration (Mapbox)
  static const String mapboxAccessToken = 'pk.eyJ1IjoiYWxpYWxiYXlhdGk0NjgiLCJhIjoiY21mYTYwam05MWs4azJsczRtMjN2ZDR1aCJ9.o9xLo4WvTnVTmm0xVsKphA';
  static const double defaultLatitude = 32.8872;  // Libya - Tripoli
  static const double defaultLongitude = 13.1913;
  static const double defaultZoom = 12.0;

  // Storage Keys
  static const String tokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userKey = 'user_data';
  static const String isLoggedInKey = 'is_logged_in';
  static const String onboardingKey = 'onboarding_completed';
  static const String languageKey = 'language';
  static const String themeKey = 'theme_mode';

  // Pagination
  static const int defaultPageSize = 10;
  static const int maxPageSize = 50;

  // File Upload
  static const int maxImageSize = 5 * 1024 * 1024; // 5MB
  static const int maxImagesCount = 5;
  static const List<String> allowedImageTypes = ['jpg', 'jpeg', 'png', 'pdf'];

  // Timeouts
  static const int connectionTimeout = 30000;
  static const int receiveTimeout = 30000;
  static const int sendTimeout = 30000;

  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 400);
  static const Duration longAnimation = Duration(milliseconds: 600);

  // Validation
  static const int minPasswordLength = 6;
  static const int maxPasswordLength = 50;
  static const int rationalIdLength = 12;
  static const int phoneLength = 10;
}

class ApiEndpoints {
  ApiEndpoints._();

  // Auth Endpoints
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String refreshToken = '/auth/refresh';
  static const String me = '/auth/me';

  // User Endpoints
  static const String users = '/users';
  static const String currentUser = '/users/me';
  static const String updateCurrentUser = '/users/me/update';
  static const String changePassword = '/users/me/change-password';
  static const String uploadProfileImage = '/users/me/upload-image';
  static const String deleteProfileImage = '/users/me/profile-image';
  static const String userStatistics = '/users/statistics';

  // Complaints Endpoints
  static const String complaints = '/complaints';
  static const String myComplaints = '/complaints/my-complaints';
  static const String complaintStatistics = '/complaints/statistics';
  static String complaintById(String id) => '/complaints/$id';
  static String complaintStatus(String id) => '/complaints/$id/status';
  static String uploadComplaintImages(String id) => '/complaints/$id/upload-images';
  static String deleteComplaintImage(String id, String filename) =>
      '/complaints/$id/images/$filename';
  static String markAsRead(String id) => '/complaints/$id/mark-read';

  // Complaint Categories Endpoints
  static const String categories = '/complaint-categories';
  static const String categoriesList = '/complaint-categories/list';
  static const String categoryStatistics = '/complaint-categories/statistics';
  static String categoryById(String id) => '/complaint-categories/$id';
  static String categoryByName(String name) => '/complaint-categories/name/$name';

  // Complaint Logs Endpoints
  static const String complaintLogs = '/complaint-logs';
  static const String logStatistics = '/complaint-logs/statistics';
  static String logsByComplaint(String complaintId) =>
      '/complaint-logs/complaint/$complaintId';
  static String timeline(String complaintId) =>
      '/complaint-logs/timeline/$complaintId';
  static String logsByUser(String userId) => '/complaint-logs/user/$userId';
  static String logById(String id) => '/complaint-logs/$id';

  // Notifications Endpoints
  static const String notifications = '/notifications';
  static const String myNotifications = '/notifications/my-notifications';
  static const String recentNotifications = '/notifications/recent';
  static const String notificationStatistics = '/notifications/statistics';
  static String notificationById(String id) => '/notifications/$id';
  static String notificationsByComplaint(String complaintId) =>
      '/notifications/complaint/$complaintId';

  // Ratings Endpoints
  static const String ratings = '/ratings';
  static const String myRatings = '/ratings/my-ratings';
  static const String ratingsWithFeedback = '/ratings/with-feedback';
  static const String ratingStatistics = '/ratings/statistics';
  static String ratingById(String id) => '/ratings/$id';
  static String ratingByComplaint(String complaintId) =>
      '/ratings/complaint/$complaintId';
  static String averageRating(String complaintId) =>
      '/ratings/average/$complaintId';
  static String checkRated(String complaintId) => '/ratings/check/$complaintId';
}

class ComplaintStatus {
  static const String pending = 'pending';
  static const String inProgress = 'in_progress';
  static const String resolved = 'resolved';
  static const String closed = 'closed';

  static String getArabicName(String status) {
    switch (status) {
      case pending:
        return 'قيد الانتظار';
      case inProgress:
        return 'قيد المعالجة';
      case resolved:
        return 'تم الحل';
      case closed:
        return 'مغلقة';
      default:
        return 'غير معروف';
    }
  }
}

class ComplaintPriority {
  static const String low = 'low';
  static const String medium = 'medium';
  static const String high = 'high';
  static const String urgent = 'urgent';

  static String getArabicName(String priority) {
    switch (priority) {
      case low:
        return 'منخفضة';
      case medium:
        return 'متوسطة';
      case high:
        return 'عالية';
      case urgent:
        return 'عاجلة';
      default:
        return 'غير معروف';
    }
  }
}

class NotificationType {
  static const String statusUpdate = 'status_update';
  static const String newComment = 'new_comment';

  static String getArabicName(String type) {
    switch (type) {
      case statusUpdate:
        return 'تحديث الحالة';
      case newComment:
        return 'تعليق جديد';
      default:
        return 'إشعار';
    }
  }
}