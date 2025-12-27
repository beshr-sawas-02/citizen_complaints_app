import 'package:get/get.dart';
import '../data/models/complaint_model.dart';
import '../data/repositories/complaint_repository.dart';
import '../data/providers/api_provider.dart';
import '../utils/helpers.dart';
import '../utils/constants.dart';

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

  Future<void> loadComplaints({bool refresh = false}) async {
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

      if (refresh) {
        complaints.value = response.complaints;
      } else {
        complaints.addAll(response.complaints);
      }

      pagination.value = response.pagination;
    } catch (e) {
      hasError.value = true;
      Helpers.showErrorSnackbar('فشل في تحميل الشكاوى');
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

      final response = await _complaintRepository.getMyComplaints(
        page: _currentPage,
        limit: AppConstants.defaultPageSize,
        status: selectedStatus.value.isNotEmpty ? selectedStatus.value : null,
        priority: selectedPriority.value.isNotEmpty ? selectedPriority.value : null,
      );

      complaints.addAll(response.complaints);
      pagination.value = response.pagination;
    } catch (e) {
      _currentPage--;
      Helpers.showErrorSnackbar('فشل في تحميل المزيد');
    } finally {
      isLoadingMore.value = false;
    }
  }

  Future<void> refresh() async {
    await loadComplaints(refresh: true);
  }

  void setStatusFilter(String status) {
    selectedStatus.value = status;
    loadComplaints(refresh: true);
  }

  void setPriorityFilter(String priority) {
    selectedPriority.value = priority;
    loadComplaints(refresh: true);
  }

  void clearFilters() {
    selectedStatus.value = '';
    selectedPriority.value = '';
    searchQuery.value = '';
    loadComplaints(refresh: true);
  }

  Future<void> deleteComplaint(String id) async {
    try {
      final confirmed = await Helpers.showConfirmDialog(
        title: 'حذف الشكوى',
        message: 'هل أنت متأكد من رغبتك في حذف هذه الشكوى؟',
        confirmText: 'حذف',
      );

      if (!confirmed) return;

      Helpers.showLoading(message: 'جاري الحذف...');

      await _complaintRepository.deleteComplaint(id);
      complaints.removeWhere((c) => c.id == id);

      Helpers.hideLoading();
      Helpers.showSuccessSnackbar('تم حذف الشكوى بنجاح');
    } catch (e) {
      Helpers.hideLoading();
      Helpers.showErrorSnackbar(e.toString());
    }
  }
}