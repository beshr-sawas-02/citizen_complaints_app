import 'package:get/get.dart';
import '../data/models/rating_model.dart';
import '../data/repositories/rating_repository.dart';
import '../data/providers/api_provider.dart';
import '../utils/helpers.dart';
import '../utils/constants.dart';

class RatingsController extends GetxController {
  late final RatingRepository _ratingRepository;

  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool hasError = false.obs;

  final RxList<RatingModel> ratings = <RatingModel>[].obs;
  final Rx<RatingPagination?> pagination = Rx<RatingPagination?>(null);
  final Rx<RatingStatistics?> statistics = Rx<RatingStatistics?>(null);

  int _currentPage = 1;

  @override
  void onInit() {
    super.onInit();
    _ratingRepository = RatingRepository(Get.find<ApiProvider>());
    loadData();
  }

  Future<void> loadData() async {
    await Future.wait([
      loadRatings(),
      loadStatistics(),
    ]);
  }

  Future<void> loadRatings({bool refresh = false}) async {
    try {
      if (refresh) {
        _currentPage = 1;
        ratings.clear();
      }

      isLoading.value = ratings.isEmpty;
      hasError.value = false;

      final response = await _ratingRepository.getMyRatings(
        page: _currentPage,
        limit: AppConstants.defaultPageSize,
      );

      if (refresh) {
        ratings.value = response.ratings;
      } else {
        ratings.addAll(response.ratings);
      }

      pagination.value = response.pagination;
    } catch (e) {
      hasError.value = true;
      Helpers.showErrorSnackbar('فشل في تحميل التقييمات');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadStatistics() async {
    try {
      statistics.value = await _ratingRepository.getStatistics();
    } catch (e) {
      print('Error loading rating statistics: $e');
    }
  }

  Future<void> loadMore() async {
    if (isLoadingMore.value) return;
    if (pagination.value == null || !pagination.value!.hasMore) return;

    try {
      isLoadingMore.value = true;
      _currentPage++;

      final response = await _ratingRepository.getMyRatings(
        page: _currentPage,
        limit: AppConstants.defaultPageSize,
      );

      ratings.addAll(response.ratings);
      pagination.value = response.pagination;
    } catch (e) {
      _currentPage--;
      Helpers.showErrorSnackbar('فشل في تحميل المزيد');
    } finally {
      isLoadingMore.value = false;
    }
  }

  Future<void> refresh() async {
    await loadData();
  }

  Future<void> deleteRating(String id) async {
    try {
      final confirmed = await Helpers.showConfirmDialog(
        title: 'حذف التقييم',
        message: 'هل أنت متأكد من حذف هذا التقييم؟',
        confirmText: 'حذف',
      );

      if (!confirmed) return;

      await _ratingRepository.deleteRating(id);
      ratings.removeWhere((r) => r.id == id);

      Helpers.showSuccessSnackbar('تم حذف التقييم');
      await loadStatistics();
    } catch (e) {
      Helpers.showErrorSnackbar(e.toString());
    }
  }
}