import 'package:get/get.dart';
import 'notifications_controller.dart';

class MainController extends GetxController {
  final RxInt currentIndex = 0.obs;

  void changePage(int index) {
    currentIndex.value = index;

    // ✅ عند الدخول لصفحة الإشعارات (index = 2)، حدد الكل كمقروء
    if (index == 2) {
      _markNotificationsAsRead();
    }
  }

  // ✅ تحديد الإشعارات كمقروءة
  void _markNotificationsAsRead() {
    try {
      final notificationsController = Get.find<NotificationsController>();
      notificationsController.markAllAsRead();
    } catch (e) {
      print('NotificationsController not found: $e');
    }
  }

  void goToHome() => changePage(0);
  void goToComplaints() => changePage(1);
  void goToNotifications() => changePage(2);
  void goToProfile() => changePage(3);
}