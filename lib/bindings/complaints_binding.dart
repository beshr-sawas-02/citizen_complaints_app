import 'package:get/get.dart';
import '../controllers/complaints_controller.dart';
import '../controllers/complaint_details_controller.dart';
import '../controllers/create_complaint_controller.dart';
import '../data/providers/api_provider.dart';
import '../data/repositories/complaint_repository.dart';
import '../data/repositories/category_repository.dart';
import '../data/repositories/rating_repository.dart';
import '../data/repositories/complaint_log_repository.dart';

class ComplaintsBinding extends Bindings {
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
    if (!Get.isRegistered<CategoryRepository>()) {
      Get.lazyPut(() => CategoryRepository(Get.find<ApiProvider>()));
    }
    if (!Get.isRegistered<RatingRepository>()) {
      Get.lazyPut(() => RatingRepository(Get.find<ApiProvider>()));
    }
    if (!Get.isRegistered<ComplaintLogRepository>()) {
      Get.lazyPut(() => ComplaintLogRepository(Get.find<ApiProvider>()));
    }

    // Controllers
    Get.lazyPut(() => ComplaintsController());
    Get.lazyPut(() => ComplaintDetailsController());
    Get.lazyPut(() => CreateComplaintController());
  }
}