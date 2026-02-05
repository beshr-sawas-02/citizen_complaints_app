import 'package:get/get.dart';
import '../data/models/complaint_model.dart';
import '../data/repositories/complaint_repository.dart';
import '../data/providers/api_provider.dart';
import '../utils/helpers.dart';
import '../utils/constants.dart';
import 'auth_controller.dart';

class ComplaintsController extends GetxController {
  late final ComplaintRepository _complaintRepository;

  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool hasError = false.obs;

  final RxList<ComplaintModel> complaints = <ComplaintModel>[].obs;
  final Rx<PaginationInfo?> pagination = Rx<PaginationInfo?>(null);

  // Filters
  final RxString selectedStatus = ''.obs;
  final RxString selectedPriority = ''.obs;
  final RxString searchQuery = ''.obs;

  int _currentPage = 1;

  @override
  void onInit() {
    super.onInit();
    _complaintRepository = ComplaintRepository(Get.find<ApiProvider>());
    loadComplaints();
  }

  // ✅ دالة للتحقق إذا يمكن عمل API call
  bool _canMakeApiCall() {
    try {
      final authController = Get.find<AuthController>();
      return authController.isLoggedIn.value && !authController.isLoggingOut.value;
    } catch (e) {
      return false;
    }
  }

  Future<void> loadComplaints({bool refresh = false}) async {
    // ✅ تحقق قبل أي API call
    if (!_canMakeApiCall()) return;

    try {
      if (refresh) {
        _currentPage = 1;
        complaints.clear();
      }

      isLoading.value = complaints.isEmpty;
      hasError.value = false;

      final response = await _complaintRepository.getMyComplaints(
        page: _currentPage,
        limit: AppConstants.defaultPageSize,
        status: selectedStatus.value.isNotEmpty ? selectedStatus.value : null,
        priority: selectedPriority.value.isNotEmpty ? selectedPriority.value : null,
      );

      // ✅ تحقق مرة ثانية بعد الـ API call
      if (!_canMakeApiCall()) return;

      if (refresh) {
        complaints.value = response.complaints;
      } else {
        complaints.addAll(response.complaints);
      }

      pagination.value = response.pagination;
    } on ApiException catch (e) {
      // ✅ إذا كان الطلب ملغي، لا تظهر error
      if (e.isCancelled) return;

      hasError.value = true;
      // ✅ تحقق قبل إظهار الـ error
      if (_canMakeApiCall()) {
        Helpers.showErrorSnackbar('فشل في تحميل الشكاوى');
      }
    } catch (e) {
      hasError.value = true;
      // ✅ تحقق قبل إظهار الـ error
      if (_canMakeApiCall()) {
        Helpers.showErrorSnackbar('فشل في تحميل الشكاوى');
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadMore() async {
    // ✅ تحقق قبل أي API call
    if (!_canMakeApiCall()) return;
    if (isLoadingMore.value) return;
    if (pagination.value == null || !pagination.value!.hasMore) return;

    try {
      isLoadingMore.value = true;
      _currentPage++;

      final response = await _complaintRepository.getMyComplaints(
        page: _currentPage,
        limit: AppConstants.defaultPageSize,
        status: selectedStatus.value.isNotEmpty ? selectedStatus.value : null,
        priority: selectedPriority.value.isNotEmpty ? selectedPriority.value : null,
      );

      // ✅ تحقق مرة ثانية بعد الـ API call
      if (!_canMakeApiCall()) return;

      complaints.addAll(response.complaints);
      pagination.value = response.pagination;
    } on ApiException catch (e) {
      if (e.isCancelled) return;

      _currentPage--;
      if (_canMakeApiCall()) {
        Helpers.showErrorSnackbar('فشل في تحميل المزيد');
      }
    } catch (e) {
      _currentPage--;
      if (_canMakeApiCall()) {
        Helpers.showErrorSnackbar('فشل في تحميل المزيد');
      }
    } finally {
      isLoadingMore.value = false;
    }
  }

  Future<void> refresh() async {
    await loadComplaints(refresh: true);
  }

  void setStatusFilter(String status) {
    if (!_canMakeApiCall()) return;
    selectedStatus.value = status;
    loadComplaints(refresh: true);
  }

  void setPriorityFilter(String priority) {
    if (!_canMakeApiCall()) return;
    selectedPriority.value = priority;
    loadComplaints(refresh: true);
  }

  void clearFilters() {
    if (!_canMakeApiCall()) return;
    selectedStatus.value = '';
    selectedPriority.value = '';
    searchQuery.value = '';
    loadComplaints(refresh: true);
  }

  Future<void> deleteComplaint(String id) async {
    // ✅ تحقق قبل أي API call
    if (!_canMakeApiCall()) return;

    try {
      final confirmed = await Helpers.showConfirmDialog(
        title: 'حذف الشكوى',
        message: 'هل أنت متأكد من رغبتك في حذف هذه الشكوى؟',
        confirmText: 'حذف',
      );

      if (!confirmed) return;

      Helpers.showLoading(message: 'جاري الحذف...');

      await _complaintRepository.deleteComplaint(id);

      // ✅ تحقق قبل تحديث الـ UI
      if (!_canMakeApiCall()) {
        Helpers.hideLoading();
        return;
      }

      complaints.removeWhere((c) => c.id == id);

      Helpers.hideLoading();
      Helpers.showSuccessSnackbar('تم حذف الشكوى بنجاح');
    } on ApiException catch (e) {
      Helpers.hideLoading();
      if (e.isCancelled) return;
      if (_canMakeApiCall()) {
        Helpers.showErrorSnackbar(e.toString());
      }
    } catch (e) {
      Helpers.hideLoading();
      if (_canMakeApiCall()) {
        Helpers.showErrorSnackbar(e.toString());
      }
    }
  }
}