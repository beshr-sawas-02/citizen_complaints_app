import 'package:get/get.dart';
import '../data/models/notification_model.dart';
import '../data/repositories/notification_repository.dart';
import '../data/providers/api_provider.dart';
import '../utils/helpers.dart';
import '../utils/constants.dart';
import '../utils/storage_service.dart';

class NotificationsController extends GetxController {
  late final NotificationRepository _notificationRepository;

  // ✅ مفتاح التخزين المحلي
  static const String _readNotificationsKey = 'read_notifications';

  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool hasError = false.obs;

  final RxList<NotificationModel> notifications = <NotificationModel>[].obs;
  final Rx<NotificationPagination?> pagination = Rx<NotificationPagination?>(null);

  // ✅ عدد الإشعارات غير المقروءة
  final RxInt unreadCount = 0.obs;

  // ✅ قائمة IDs الإشعارات المقروءة (محفوظة محلياً)
  Set<String> _readNotificationIds = {};

  int _currentPage = 1;

  @override
  void onInit() {
    super.onInit();
    _notificationRepository = NotificationRepository(Get.find<ApiProvider>());
    _loadReadNotificationsFromStorage();
    loadNotifications();
  }

  // ✅ تحميل قائمة الإشعارات المقروءة من التخزين المحلي
  void _loadReadNotificationsFromStorage() {
    final List<dynamic>? savedIds = StorageService.read<List<dynamic>>(_readNotificationsKey);
    if (savedIds != null) {
      _readNotificationIds = savedIds.cast<String>().toSet();
    }
  }

  // ✅ حفظ قائمة الإشعارات المقروءة في التخزين المحلي
  void _saveReadNotificationsToStorage() {
    StorageService.write(_readNotificationsKey, _readNotificationIds.toList());
  }

  // ✅ التحقق إذا كان الإشعار مقروء
  bool isNotificationRead(String notificationId) {
    return _readNotificationIds.contains(notificationId);
  }

  Future<void> loadNotifications({bool refresh = false}) async {
    try {
      if (refresh) {
        _currentPage = 1;
        notifications.clear();
      }

      isLoading.value = notifications.isEmpty;
      hasError.value = false;

      final response = await _notificationRepository.getMyNotifications(
        page: _currentPage,
        limit: AppConstants.defaultPageSize,
      );

      if (refresh) {
        notifications.value = response.notifications;
      } else {
        notifications.addAll(response.notifications);
      }

      pagination.value = response.pagination;

      // ✅ تحديث عدد الإشعارات غير المقروءة
      _updateUnreadCount();
    } catch (e) {
      hasError.value = true;
      Helpers.showErrorSnackbar('فشل في تحميل الإشعارات');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadMore() async {
    if (isLoadingMore.value) return;
    if (pagination.value == null || !pagination.value!.hasMore) return;

    try {
      isLoadingMore.value = true;
      _currentPage++;

      final response = await _notificationRepository.getMyNotifications(
        page: _currentPage,
        limit: AppConstants.defaultPageSize,
      );

      notifications.addAll(response.notifications);
      pagination.value = response.pagination;

      // ✅ تحديث عدد الإشعارات غير المقروءة
      _updateUnreadCount();
    } catch (e) {
      _currentPage--;
      Helpers.showErrorSnackbar('فشل في تحميل المزيد');
    } finally {
      isLoadingMore.value = false;
    }
  }

  Future<void> refresh() async {
    await loadNotifications(refresh: true);
  }

  // ✅ تحديث عدد الإشعارات غير المقروءة
  void _updateUnreadCount() {
    unreadCount.value = notifications
        .where((n) => !_readNotificationIds.contains(n.id))
        .length;
  }

  // ✅ تحديد جميع الإشعارات كمقروءة (محلياً فقط)
  void markAllAsRead() {
    if (unreadCount.value == 0) return;

    // إضافة كل IDs الإشعارات للقائمة المقروءة
    for (var notification in notifications) {
      _readNotificationIds.add(notification.id);
    }

    // حفظ في التخزين المحلي
    _saveReadNotificationsToStorage();

    // تحديث العدد
    unreadCount.value = 0;
  }

  // ✅ تحديد إشعار واحد كمقروء (محلياً فقط)
  void markAsRead(String notificationId) {
    if (!_readNotificationIds.contains(notificationId)) {
      _readNotificationIds.add(notificationId);
      _saveReadNotificationsToStorage();
      _updateUnreadCount();
    }
  }

  Future<void> deleteNotification(String id) async {
    try {
      await _notificationRepository.deleteNotification(id);
      notifications.removeWhere((n) => n.id == id);

      // ✅ إزالة من القائمة المقروءة أيضاً
      _readNotificationIds.remove(id);
      _saveReadNotificationsToStorage();

      _updateUnreadCount();
      Helpers.showSuccessSnackbar('تم حذف الإشعار');
    } catch (e) {
      Helpers.showErrorSnackbar(e.toString());
    }
  }
}