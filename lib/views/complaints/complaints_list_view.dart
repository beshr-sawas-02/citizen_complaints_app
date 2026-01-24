import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../utils/constants.dart';
import '../../controllers/complaints_controller.dart';
import '../../routes/app_routes.dart';

class ComplaintsListView extends StatefulWidget {
  const ComplaintsListView({super.key});

  @override
  State<ComplaintsListView> createState() => _ComplaintsListViewState();
}

class _ComplaintsListViewState extends State<ComplaintsListView>
    with RouteAware {
  late final ComplaintsController controller;
  final RouteObserver<ModalRoute<void>> routeObserver =
  Get.find<RouteObserver<ModalRoute<void>>>();

  @override
  void initState() {
    super.initState();
    controller = Get.put(ComplaintsController());
    // ✅ تحديث عند أول دخول
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.refresh();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // الاشتراك في RouteAware لمعرفة متى نرجع للصفحة
    routeObserver.subscribe(this, ModalRoute.of(context)!);
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  // ✅ يتم استدعاؤها عند الرجوع لهذه الصفحة
  @override
  void didPopNext() {
    super.didPopNext();
    controller.refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: Obx(() {
        if (controller.isLoading.value && controller.complaints.isEmpty) {
          return _buildLoading();
        }

        if (controller.hasError.value && controller.complaints.isEmpty) {
          return _buildError(controller);
        }

        if (controller.complaints.isEmpty) {
          return _buildEmpty();
        }

        return _buildContent(controller);
      }),
      floatingActionButton: FloatingActionButton(
        heroTag: 'complaints_fab',
        backgroundColor: const Color(0xFF2D3436),
        onPressed: () async {
          final result = await Get.toNamed(AppRoutes.createComplaint);
          // ✅ تحديث بعد إنشاء شكوى جديدة
          if (result == true) {
            controller.refresh();
          }
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildContent(ComplaintsController controller) {
    return RefreshIndicator(
      onRefresh: controller.refresh,
      color: const Color(0xFF2D3436),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          // Header
          SliverToBoxAdapter(
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'شكاواي',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF2D3436),
                        ),
                      ),
                    ),
                    _buildHeaderButton(
                      icon: Icons.tune_rounded,
                      onTap: () {},
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Filter Chips
          SliverToBoxAdapter(
            child: _buildFilterChips(controller),
          ),

          // List
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
            sliver: Obx(() => SliverList(
              delegate: SliverChildBuilderDelegate(
                    (context, index) {
                  if (index == controller.complaints.length) {
                    if (controller.isLoadingMore.value) {
                      return const Padding(
                        padding: EdgeInsets.all(20),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFF2D3436),
                            strokeWidth: 2,
                          ),
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  }

                  final complaint = controller.complaints[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _buildComplaintCard(complaint, controller),
                  );
                },
                childCount: controller.complaints.length +
                    (controller.isLoadingMore.value ? 1 : 0),
              ),
            )),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, color: const Color(0xFF2D3436), size: 22),
      ),
    );
  }

  Widget _buildFilterChips(ComplaintsController controller) {
    final hasFilters = controller.selectedStatus.value.isNotEmpty ||
        controller.selectedPriority.value.isNotEmpty;

    if (!hasFilters) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        children: [
          if (controller.selectedStatus.value.isNotEmpty)
            _buildChip(
              ComplaintStatus.getArabicName(controller.selectedStatus.value),
              const Color(0xFF3498DB),
                  () => controller.setStatusFilter(''),
            ),
          if (controller.selectedPriority.value.isNotEmpty) ...[
            const SizedBox(width: 8),
            _buildChip(
              ComplaintPriority.getArabicName(controller.selectedPriority.value),
              const Color(0xFFF39C12),
                  () => controller.setPriorityFilter(''),
            ),
          ],
          const Spacer(),
          GestureDetector(
            onTap: controller.clearFilters,
            child: Text(
              'مسح',
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.grey[500],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChip(String label, Color color, VoidCallback onRemove) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: onRemove,
            child: Icon(Icons.close_rounded, size: 16, color: color),
          ),
        ],
      ),
    );
  }

  Widget _buildComplaintCard(
      dynamic complaint, ComplaintsController controller) {
    return GestureDetector(
      onTap: () async {
        HapticFeedback.lightImpact();
        final result = await Get.toNamed(
          AppRoutes.complaintDetails,
          arguments: complaint.id,
        );
        if (result == true) controller.refresh();
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: _getStatusColor(complaint.status).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _getStatusIcon(complaint.status),
                    color: _getStatusColor(complaint.status),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        complaint.title ?? 'بدون عنوان',
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF2D3436),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '#${complaint.complaintId ?? ''}',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 12,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 16,
                  color: Colors.grey[400],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(complaint.status).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _getStatusText(complaint.status),
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: _getStatusColor(complaint.status),
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  _formatDate(complaint.createdAt),
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoading() {
    return SafeArea(
      child: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: 5,
        itemBuilder: (_, __) => Container(
          margin: const EdgeInsets.only(bottom: 12),
          height: 100,
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return RefreshIndicator(
      onRefresh: controller.refresh,
      color: const Color(0xFF2D3436),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.8,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.inbox_rounded, size: 64, color: Colors.grey[300]),
                const SizedBox(height: 16),
                const Text(
                  'لا توجد شكاوى',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF2D3436),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'لم تقم بتقديم أي شكوى بعد',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 14,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildError(ComplaintsController controller) {
    return SafeArea(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Color(0xFFE74C3C)),
            const SizedBox(height: 16),
            const Text(
              'حدث خطأ',
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => controller.loadComplaints(refresh: true),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2D3436),
              ),
              child: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String? status) {
    switch (status) {
      case 'pending':
        return const Color(0xFFF39C12);
      case 'in_progress':
        return const Color(0xFF3498DB);
      case 'resolved':
        return const Color(0xFF27AE60);
      case 'closed':
        return const Color(0xFF95A5A6);
      default:
        return const Color(0xFF95A5A6);
    }
  }

  IconData _getStatusIcon(String? status) {
    switch (status) {
      case 'pending':
        return Icons.schedule_rounded;
      case 'in_progress':
        return Icons.sync_rounded;
      case 'resolved':
        return Icons.check_circle_rounded;
      case 'closed':
        return Icons.archive_rounded;
      default:
        return Icons.help_outline_rounded;
    }
  }

  String _getStatusText(String? status) {
    switch (status) {
      case 'pending':
        return 'قيد الانتظار';
      case 'in_progress':
        return 'قيد المعالجة';
      case 'resolved':
        return 'تم الحل';
      case 'closed':
        return 'مغلقة';
      default:
        return 'غير معروف';
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 60) return 'منذ ${diff.inMinutes} د';
    if (diff.inHours < 24) return 'منذ ${diff.inHours} س';
    if (diff.inDays < 7) return 'منذ ${diff.inDays} يوم';
    return '${date.day}/${date.month}/${date.year}';
  }
}