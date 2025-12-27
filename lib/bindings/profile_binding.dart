import 'package:get/get.dart';
import '../controllers/profile_controller.dart';
import '../data/providers/api_provider.dart';
import '../data/repositories/auth_repository.dart';

class ProfileBinding extends Bindings {
  @override
  void dependencies() {
    // Ensure API Provider exists
    if (!Get.isRegistered<ApiProvider>()) {
      Get.put(ApiProvider(), permanent: true);
    }

    // Repository
    if (!Get.isRegistered<AuthRepository>()) {
      Get.lazyPut(() => AuthRepository(Get.find<ApiProvider>()));
    }

    // Controller
    Get.lazyPut(() => ProfileController());
  }
}