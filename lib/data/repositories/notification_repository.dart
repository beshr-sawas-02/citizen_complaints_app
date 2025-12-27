import '../models/notification_model.dart';
import '../providers/api_provider.dart';
import '../../utils/constants.dart';

class NotificationRepository {
  final ApiProvider _apiProvider;

  NotificationRepository(this._apiProvider);

  // Get All Notifications
  Future<NotificationsResponse> getNotifications({
    int page = 1,
    int limit = 10,
    String? type,
    String? complaintId,
    String sortBy = 'createdAt',
    String sortOrder = 'desc',
  }) async {
    final queryParams = {
      'page': page.toString(),
      'limit': limit.toString(),
      'sortBy': sortBy,
      'sortOrder': sortOrder,
    };

    if (type != null) queryParams['type'] = type;
    if (complaintId != null) queryParams['complaintId'] = complaintId;

    final response = await _apiProvider.get(
      ApiEndpoints.notifications,
      queryParameters: queryParams,
    );

    return NotificationsResponse.fromJson(response.data);
  }

  // Get My Notifications
  Future<NotificationsResponse> getMyNotifications({
    int page = 1,
    int limit = 10,
    String? type,
    String sortBy = 'createdAt',
    String sortOrder = 'desc',
  }) async {
    final queryParams = {
      'page': page.toString(),
      'limit': limit.toString(),
      'sortBy': sortBy,
      'sortOrder': sortOrder,
    };

    if (type != null) queryParams['type'] = type;

    final response = await _apiProvider.get(
      ApiEndpoints.myNotifications,
      queryParameters: queryParams,
    );

    return NotificationsResponse.fromJson(response.data);
  }

  // Get Recent Notifications
  Future<List<NotificationModel>> getRecentNotifications({int limit = 10}) async {
    final response = await _apiProvider.get(
      ApiEndpoints.recentNotifications,
      queryParameters: {'limit': limit.toString()},
    );

    if (response.data is List) {
      return (response.data as List)
          .map((e) => NotificationModel.fromJson(e))
          .toList();
    }

    return [];
  }

  // Get Single Notification
  Future<NotificationModel> getNotification(String id) async {
    final response = await _apiProvider.get(ApiEndpoints.notificationById(id));
    return NotificationModel.fromJson(response.data);
  }

  // Get Notifications by Complaint
  Future<List<NotificationModel>> getNotificationsByComplaint(
      String complaintId) async {
    final response =
    await _apiProvider.get(ApiEndpoints.notificationsByComplaint(complaintId));

    if (response.data is List) {
      return (response.data as List)
          .map((e) => NotificationModel.fromJson(e))
          .toList();
    }

    return [];
  }

  // Delete Notification
  Future<void> deleteNotification(String id) async {
    await _apiProvider.delete(ApiEndpoints.notificationById(id));
  }

  // Get Statistics
  Future<NotificationStatistics> getStatistics() async {
    final response = await _apiProvider.get(ApiEndpoints.notificationStatistics);
    return NotificationStatistics.fromJson(response.data);
  }
}