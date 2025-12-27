import 'package:get/get.dart';
import '../data/providers/api_provider.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/complaint_repository.dart';
import '../data/repositories/category_repository.dart';
import '../data/repositories/notification_repository.dart';
import '../data/repositories/rating_repository.dart';
import '../data/repositories/complaint_log_repository.dart';
import '../controllers/auth_controller.dart';

class AppBinding extends Bindings {
  @override
  void dependencies() {
    // API Provider
    Get.put(ApiProvider(), permanent: true);

    // Repositories
    Get.lazyPut(() => AuthRepository(Get.find<ApiProvider>()), fenix: true);
    Get.lazyPut(() => ComplaintRepository(Get.find<ApiProvider>()), fenix: true);
    Get.lazyPut(() => CategoryRepository(Get.find<ApiProvider>()), fenix: true);
    Get.lazyPut(() => NotificationRepository(Get.find<ApiProvider>()), fenix: true);
    Get.lazyPut(() => RatingRepository(Get.find<ApiProvider>()), fenix: true);
    Get.lazyPut(() => ComplaintLogRepository(Get.find<ApiProvider>()), fenix: true);

    // Auth Controller - global
    Get.put(AuthController(), permanent: true);
  }
}