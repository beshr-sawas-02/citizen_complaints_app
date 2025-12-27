import 'package:get/get.dart';
import '../controllers/ratings_controller.dart';
import '../data/providers/api_provider.dart';
import '../data/repositories/rating_repository.dart';

class RatingsBinding extends Bindings {
  @override
  void dependencies() {
    // Ensure API Provider exists
    if (!Get.isRegistered<ApiProvider>()) {
      Get.put(ApiProvider(), permanent: true);
    }

    // Repository
    if (!Get.isRegistered<RatingRepository>()) {
      Get.lazyPut(() => RatingRepository(Get.find<ApiProvider>()));
    }

    // Controller
    Get.lazyPut(() => RatingsController());
  }
}