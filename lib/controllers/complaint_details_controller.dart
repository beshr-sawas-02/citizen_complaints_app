import 'package:get/get.dart';
import '../data/models/complaint_model.dart';
import '../data/models/complaint_log_model.dart';
import '../data/models/rating_model.dart';
import '../data/repositories/complaint_repository.dart';
import '../data/repositories/complaint_log_repository.dart';
import '../data/repositories/rating_repository.dart';
import '../data/providers/api_provider.dart';
import '../utils/helpers.dart';

class ComplaintDetailsController extends GetxController {
  late final ComplaintRepository _complaintRepository;
  late final ComplaintLogRepository _logRepository;
  late final RatingRepository _ratingRepository;

  final RxBool isLoading = false.obs;
  final RxBool isSubmittingRating = false.obs;

  final Rx<ComplaintModel?> complaint = Rx<ComplaintModel?>(null);
  final RxList<ComplaintLogModel> timeline = <ComplaintLogModel>[].obs;
  final Rx<RatingModel?> rating = Rx<RatingModel?>(null);
  final RxBool hasRated = false.obs;

  String? _complaintId;

  @override
  void onInit() {
    super.onInit();
    _complaintRepository = ComplaintRepository(Get.find<ApiProvider>());
    _logRepository = ComplaintLogRepository(Get.find<ApiProvider>());
    _ratingRepository = RatingRepository(Get.find<ApiProvider>());

    // ✅ استخراج الـ ID من الـ arguments بكل الطرق الممكنة
    _complaintId = _extractComplaintId(Get.arguments);

    print('🔍 Extracted complaintId: $_complaintId'); // Debug

    if (_complaintId != null && _complaintId!.isNotEmpty) {
      loadComplaintDetails();
    }
  }

  // ✅ دالة لاستخراج الـ ID من أي نوع من الـ arguments
  String? _extractComplaintId(dynamic arguments) {
    if (arguments == null) return null;

    // إذا كان String مباشرة
    if (arguments is String) {
      return arguments;
    }

    // إذا كان Map
    if (arguments is Map) {
      // جرب 'id' أو '_id'
      final id = arguments['id'] ?? arguments['_id'];
      if (id != null) {
        return id.toString();
      }
    }

    return null;
  }

  Future<void> loadComplaintDetails() async {
    if (_complaintId == null || _complaintId!.isEmpty) return;

    try {
      isLoading.value = true;

      await Future.wait([
        _loadComplaint(),
        _loadTimeline(),
        _checkRating(),
      ]);
    } catch (e) {
      Helpers.showErrorSnackbar('فشل في تحميل تفاصيل الشكوى');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _loadComplaint() async {
    try {
      complaint.value = await _complaintRepository.getComplaint(_complaintId!);
    } catch (e) {
      print('Error loading complaint: $e');
      // Show error and go back if unauthorized
      if (e.toString().contains('403') || e.toString().contains('صلاحية')) {
        Helpers.showErrorSnackbar('ليس لديك صلاحية للوصول لهذه الشكوى');
        Future.delayed(const Duration(seconds: 1), () => Get.back());
      }
    }
  }

  Future<void> _loadTimeline() async {
    try {
      timeline.value = await _logRepository.getTimeline(_complaintId!);
    } catch (e) {
      print('Error loading timeline: $e');
    }
  }

  Future<void> _checkRating() async {
    try {
      hasRated.value = await _ratingRepository.hasUserRated(_complaintId!);
      if (hasRated.value) {
        rating.value = await _ratingRepository.getRatingByComplaint(_complaintId!);
      }
    } catch (e) {
      print('Error checking rating: $e');
    }
  }

  Future<void> refresh() async {
    await loadComplaintDetails();
  }

  Future<bool> submitRating({
    required int ratingValue,
    String? feedback,
  }) async {
    if (_complaintId == null) return false;

    try {
      isSubmittingRating.value = true;

      final newRating = await _ratingRepository.createRating(
        complaintId: _complaintId!,
        rating: ratingValue,
        feedback: feedback,
      );

      rating.value = newRating;
      hasRated.value = true;

      Helpers.showSuccessSnackbar('تم إرسال التقييم بنجاح');
      return true;
    } catch (e) {
      Helpers.showErrorSnackbar(e.toString());
      return false;
    } finally {
      isSubmittingRating.value = false;
    }
  }

  Future<bool> updateRating({
    required int ratingValue,
    String? feedback,
  }) async {
    if (rating.value == null) return false;

    try {
      isSubmittingRating.value = true;

      final updatedRating = await _ratingRepository.updateRating(
        id: rating.value!.id,
        rating: ratingValue,
        feedback: feedback,
      );

      rating.value = updatedRating;

      Helpers.showSuccessSnackbar('تم تحديث التقييم بنجاح');
      return true;
    } catch (e) {
      Helpers.showErrorSnackbar(e.toString());
      return false;
    } finally {
      isSubmittingRating.value = false;
    }
  }

  Future<void> deleteComplaint() async {
    if (_complaintId == null) return;

    try {
      final confirmed = await Helpers.showConfirmDialog(
        title: 'حذف الشكوى',
        message: 'هل أنت متأكد من رغبتك في حذف هذه الشكوى؟',
        confirmText: 'حذف',
      );

      if (!confirmed) return;

      Helpers.showLoading(message: 'جاري الحذف...');

      await _complaintRepository.deleteComplaint(_complaintId!);

      Helpers.hideLoading();
      Helpers.showSuccessSnackbar('تم حذف الشكوى بنجاح');

      Get.back(result: true);
    } catch (e) {
      Helpers.hideLoading();
      Helpers.showErrorSnackbar(e.toString());
    }
  }

  bool get canRate {
    if (complaint.value == null) return false;
    return complaint.value!.isResolved || complaint.value!.isClosed;
  }
}