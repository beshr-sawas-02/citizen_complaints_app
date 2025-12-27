import 'package:get/get.dart';
import '../data/models/notification_model.dart';
import '../data/repositories/notification_repository.dart';
import '../data/providers/api_provider.dart';
import '../utils/helpers.dart';
import '../utils/constants.dart';

class NotificationsController extends GetxController {
  late final NotificationRepository _notificationRepository;

  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool hasError = false.obs;

  final RxList<NotificationModel> notifications = <NotificationModel>[].obs;
  final Rx<NotificationPagination?> pagination = Rx<NotificationPagination?>(null);

  int _currentPage = 1;

  @override
  void onInit() {
    super.onInit();
    _notificationRepository = NotificationRepository(Get.find<ApiProvider>());
    loadNotifications();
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

  Future<void> deleteNotification(String id) async {
    try {
      await _notificationRepository.deleteNotification(id);
      notifications.removeWhere((n) => n.id == id);
      Helpers.showSuccessSnackbar('تم حذف الإشعار');
    } catch (e) {
      Helpers.showErrorSnackbar(e.toString());
    }
  }
}