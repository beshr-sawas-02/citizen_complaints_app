import 'package:get/get.dart';
import '../controllers/home_controller.dart';
import '../controllers/main_controller.dart';
import '../data/providers/api_provider.dart';
import '../data/repositories/complaint_repository.dart';
import '../data/repositories/notification_repository.dart';
import '../data/repositories/category_repository.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    // Ensure API Provider exists
    if (!Get.isRegistered<ApiProvider>()) {
      Get.put(ApiProvider(), permanent: true);
    }

    // Repositories
    if (!Get.isRegistered<ComplaintRepository>()) {
      Get.lazyPut(() => ComplaintRepository(Get.find<ApiProvider>()));
    }
    if (!Get.isRegistered<NotificationRepository>()) {
      Get.lazyPut(() => NotificationRepository(Get.find<ApiProvider>()));
    }
    if (!Get.isRegistered<CategoryRepository>()) {
      Get.lazyPut(() => CategoryRepository(Get.find<ApiProvider>()));
    }

    // Controllers
    Get.lazyPut(() => MainController());
    Get.lazyPut(() => HomeController());
  }
}