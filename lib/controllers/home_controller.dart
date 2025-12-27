import 'package:get/get.dart';
import '../data/models/complaint_model.dart';
import '../data/models/notification_model.dart';
import '../data/repositories/complaint_repository.dart';
import '../data/repositories/notification_repository.dart';
import '../data/providers/api_provider.dart';
import '../utils/helpers.dart';

class HomeController extends GetxController {
  late final ComplaintRepository _complaintRepository;
  late final NotificationRepository _notificationRepository;

  final RxBool isLoading = false.obs;
  final RxBool isRefreshing = false.obs;

  final Rx<ComplaintStatistics?> statistics = Rx<ComplaintStatistics?>(null);
  final RxList<ComplaintModel> recentComplaints = <ComplaintModel>[].obs;
  final RxList<NotificationModel> recentNotifications = <NotificationModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    _complaintRepository = ComplaintRepository(Get.find<ApiProvider>());
    _notificationRepository = NotificationRepository(Get.find<ApiProvider>());
    loadData();
  }

  Future<void> loadData() async {
    try {
      isLoading.value = true;
      await Future.wait([
        _loadStatistics(),
        _loadRecentComplaints(),
        _loadRecentNotifications(),
      ]);
    } catch (e) {
      Helpers.showErrorSnackbar('فشل في تحميل البيانات');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshData() async {
    try {
      isRefreshing.value = true;
      await Future.wait([
        _loadStatistics(),
        _loadRecentComplaints(),
        _loadRecentNotifications(),
      ]);
    } catch (e) {
      Helpers.showErrorSnackbar('فشل في تحديث البيانات');
    } finally {
      isRefreshing.value = false;
    }
  }

  Future<void> _loadStatistics() async {
    try {
      statistics.value = await _complaintRepository.getStatistics();
    } catch (e) {
      print('Error loading statistics: $e');
    }
  }

  Future<void> _loadRecentComplaints() async {
    try {
      final response = await _complaintRepository.getMyComplaints(
        page: 1,
        limit: 3,
      );
      recentComplaints.value = response.complaints;
    } catch (e) {
      print('Error loading recent complaints: $e');
    }
  }

  Future<void> _loadRecentNotifications() async {
    try {
      final notifications = await _notificationRepository.getRecentNotifications(
        limit: 3,
      );
      recentNotifications.value = notifications;
    } catch (e) {
      print('Error loading recent notifications: $e');
    }
  }
}