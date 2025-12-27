import 'package:get/get.dart';
import '../controllers/notifications_controller.dart';
import '../data/providers/api_provider.dart';
import '../data/repositories/notification_repository.dart';

class NotificationsBinding extends Bindings {
  @override
  void dependencies() {
    // Ensure API Provider exists
    if (!Get.isRegistered<ApiProvider>()) {
      Get.put(ApiProvider(), permanent: true);
    }

    // Repository
    if (!Get.isRegistered<NotificationRepository>()) {
      Get.lazyPut(() => NotificationRepository(Get.find<ApiProvider>()));
    }

    // Controller
    Get.lazyPut(() => NotificationsController());
  }
}