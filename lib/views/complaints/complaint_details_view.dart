import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../utils/helpers.dart';
import '../../controllers/complaint_details_controller.dart';
import '../../widgets/image_viewer.dart';
import '../../widgets/rating_dialog.dart';

class ComplaintDetailsView extends StatelessWidget {
  const ComplaintDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ComplaintDetailsController());

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const _LoadingState();
        }

        final complaint = controller.complaint.value;
        if (complaint == null) {
          return const _ErrorState();
        }

        return _ContentView(controller: controller, complaint: complaint);
      }),
    );
  }
}

// ══════════════════════════════════════════════════════════════
// CONTENT VIEW
// ══════════════════════════════════════════════════════════════

class _ContentView extends StatelessWidget {
  final ComplaintDetailsController controller;
  final dynamic complaint;

  const _ContentView({
    required this.controller,
    required this.complaint,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: controller.refresh,
      color: const Color(0xFF2D3436),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          // Custom App Bar
          _CustomAppBar(controller: controller, complaint: complaint),

          // Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Status Card
                  _StatusCard(complaint: complaint),

                  const SizedBox(height: 16),

                  // Details Card
                  _DetailsCard(complaint: complaint),

                  // Images
                  if (complaint.images.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _ImagesCard(complaint: complaint),
                  ],

                  const SizedBox(height: 16),

                  // Timeline
                  _TimelineCard(controller: controller),

                  // Rating
                  if (controller.canRate) ...[
                    const SizedBox(height: 16),
                    _RatingCard(controller: controller),
                  ],

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
// CUSTOM APP BAR
// ══════════════════════════════════════════════════════════════

class _CustomAppBar extends StatelessWidget {
  final ComplaintDetailsController controller;
  final dynamic complaint;

  const _CustomAppBar({
    required this.controller,
    required this.complaint,
  });

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 180,
      pinned: true,
      backgroundColor: const Color(0xFF2D3436),
      leading: IconButton(
        icon: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
        ),
        onPressed: () => Get.back(),
      ),
      actions: [
        IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.more_vert_rounded, size: 18),
          ),
          onPressed: () => _showOptionsMenu(context),
        ),
        const SizedBox(width: 8),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF2D3436), Color(0xFF636E72)],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    '#${complaint.complaintId}',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 13,
                      color: Colors.white.withOpacity(0.7),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    complaint.title ?? 'بدون عنوان',
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showOptionsMenu(BuildContext context) {
    HapticFeedback.lightImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Color(0xFFE74C3C)),
              title: const Text(
                'حذف الشكوى',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  color: Color(0xFFE74C3C),
                  fontWeight: FontWeight.w600,
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                controller.deleteComplaint();
              },
            ),
            SizedBox(height: MediaQuery.of(context).padding.bottom + 10),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
// STATUS CARD
// ══════════════════════════════════════════════════════════════

class _StatusCard extends StatelessWidget {
  final dynamic complaint;

  const _StatusCard({required this.complaint});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Status
          Expanded(
            child: _StatusItem(
              label: 'الحالة',
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _getStatusColor(complaint.status).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  _getStatusText(complaint.status),
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: _getStatusColor(complaint.status),
                  ),
                ),
              ),
            ),
          ),

          Container(
            width: 1,
            height: 50,
            color: Colors.grey[200],
          ),

          // Priority
          Expanded(
            child: _StatusItem(
              label: 'الأولوية',
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _getPriorityColor(complaint.priority).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  _getPriorityText(complaint.priority),
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: _getPriorityColor(complaint.priority),
                  ),
                ),
              ),
            ),
          ),

          Container(
            width: 1,
            height: 50,
            color: Colors.grey[200],
          ),

          // Date
          Expanded(
            child: _StatusItem(
              label: 'التاريخ',
              child: Text(
                _formatDate(complaint.createdAt),
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2D3436),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String? status) {
    switch (status) {
      case 'pending': return const Color(0xFFF39C12);
      case 'in_progress': return const Color(0xFF3498DB);
      case 'resolved': return const Color(0xFF27AE60);
      case 'closed': return const Color(0xFF95A5A6);
      default: return const Color(0xFF95A5A6);
    }
  }

  String _getStatusText(String? status) {
    switch (status) {
      case 'pending': return 'انتظار';
      case 'in_progress': return 'معالجة';
      case 'resolved': return 'تم الحل';
      case 'closed': return 'مغلقة';
      default: return 'غير معروف';
    }
  }

  Color _getPriorityColor(String? priority) {
    switch (priority) {
      case 'low': return const Color(0xFF27AE60);
      case 'medium': return const Color(0xFFF39C12);
      case 'high': return const Color(0xFFE74C3C);
      case 'urgent': return const Color(0xFF9B59B6);
      default: return const Color(0xFF95A5A6);
    }
  }

  String _getPriorityText(String? priority) {
    switch (priority) {
      case 'low': return 'منخفضة';
      case 'medium': return 'متوسطة';
      case 'high': return 'عالية';
      case 'urgent': return 'عاجلة';
      default: return '-';
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '-';
    return '${date.day}/${date.month}';
  }
}

class _StatusItem extends StatelessWidget {
  final String label;
  final Widget child;

  const _StatusItem({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 11,
            color: Colors.grey[500],
          ),
        ),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}

// ══════════════════════════════════════════════════════════════
// DETAILS CARD
// ══════════════════════════════════════════════════════════════

class _DetailsCard extends StatelessWidget {
  final dynamic complaint;

  const _DetailsCard({required this.complaint});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
          const Text(
            'التفاصيل',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF2D3436),
            ),
          ),
          const SizedBox(height: 16),

          // Description
          Text(
            complaint.description ?? 'لا يوجد وصف',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 14,
              color: Colors.grey[700],
              height: 1.6,
            ),
          ),

          const SizedBox(height: 20),

          // Info Rows
          if (complaint.categoryName != null && complaint.categoryName.isNotEmpty)
            _InfoRow(
              icon: Icons.category_rounded,
              label: 'التصنيف',
              value: complaint.categoryName,
            ),

          if (complaint.location != null && complaint.location!.isNotEmpty)
            _InfoRow(
              icon: Icons.location_on_rounded,
              label: 'الموقع',
              value: complaint.location!,
            ),

          _InfoRow(
            icon: Icons.calendar_today_rounded,
            label: 'تاريخ التقديم',
            value: Helpers.formatDateTime(complaint.createdAt),
          ),

          if (complaint.resolvedAt != null)
            _InfoRow(
              icon: Icons.check_circle_rounded,
              label: 'تاريخ الحل',
              value: Helpers.formatDateTime(complaint.resolvedAt),
              isLast: true,
            ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isLast;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFF2D3436).withOpacity(0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: const Color(0xFF2D3436)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11,
                    color: Colors.grey[500],
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF2D3436),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
// IMAGES CARD
// ══════════════════════════════════════════════════════════════

class _ImagesCard extends StatelessWidget {
  final dynamic complaint;

  const _ImagesCard({required this.complaint});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
              const Text(
                'الصور المرفقة',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF2D3436),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFF2D3436).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${complaint.images.length}',
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2D3436),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 90,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: complaint.images.length,
              itemBuilder: (context, index) {
                final image = complaint.images[index];
                return GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    Get.to(() => ImageViewer(
                      images: complaint.images
                          .map((i) => i.fileUrl)
                          .toList()
                          .cast<String>(),
                      initialIndex: index,
                    ));
                  },
                  child: Container(
                    width: 90,
                    margin: EdgeInsets.only(
                      left: index == complaint.images.length - 1 ? 0 : 10,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        image.fileUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: Colors.grey[200],
                          child: Icon(
                            Icons.broken_image_rounded,
                            color: Colors.grey[400],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
// TIMELINE CARD
// ══════════════════════════════════════════════════════════════

class _TimelineCard extends StatelessWidget {
  final ComplaintDetailsController controller;

  const _TimelineCard({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
          const Text(
            'سجل الشكوى',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF2D3436),
            ),
          ),
          const SizedBox(height: 16),

          if (controller.timeline.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Icon(Icons.history_rounded, size: 40, color: Colors.grey[300]),
                    const SizedBox(height: 8),
                    Text(
                      'لا يوجد سجل حتى الآن',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 13,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ...List.generate(controller.timeline.length, (index) {
              final log = controller.timeline[index];
              final isLast = index == controller.timeline.length - 1;
              return _TimelineEntry(log: log, isLast: isLast);
            }),
        ],
      ),
    );
  }
}

class _TimelineEntry extends StatelessWidget {
  final dynamic log;
  final bool isLast;

  const _TimelineEntry({required this.log, required this.isLast});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Timeline indicator
        Column(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: _getTypeColor(log.actionType),
                shape: BoxShape.circle,
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 50,
                color: Colors.grey[200],
              ),
          ],
        ),
        const SizedBox(width: 14),

        // Content
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  log.description ?? 'تحديث',
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF2D3436),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  Helpers.formatDateTime(log.createdAt),
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Color _getTypeColor(String? actionType) {
    switch (actionType) {
      case 'status_update': return const Color(0xFF3498DB);
      case 'assigned': return const Color(0xFF9B59B6);
      case 'created': return const Color(0xFF27AE60);
      case 'note': return const Color(0xFFF39C12);
      default: return const Color(0xFF95A5A6);
    }
  }
}

// ══════════════════════════════════════════════════════════════
// RATING CARD
// ══════════════════════════════════════════════════════════════

class _RatingCard extends StatelessWidget {
  final ComplaintDetailsController controller;

  const _RatingCard({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() => Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'تقييم الخدمة',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF2D3436),
                ),
              ),
              if (controller.hasRated.value && controller.rating.value != null)
                Row(
                  children: List.generate(5, (index) {
                    return Icon(
                      index < controller.rating.value!.rating
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      color: const Color(0xFFF39C12),
                      size: 20,
                    );
                  }),
                ),
            ],
          ),
          const SizedBox(height: 16),

          if (controller.hasRated.value && controller.rating.value != null) ...[
            if (controller.rating.value!.feedback != null &&
                controller.rating.value!.feedback!.isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFAFAFA),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  controller.rating.value!.feedback!,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 13,
                    color: Colors.grey[700],
                  ),
                ),
              ),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () => _showRatingDialog(controller, isUpdate: true),
              child: Text(
                'تعديل التقييم',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[500],
                ),
              ),
            ),
          ] else ...[
            Text(
              'شاركنا رأيك في جودة الخدمة المقدمة',
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 13,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 14),
            GestureDetector(
              onTap: () => _showRatingDialog(controller),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFF2D3436),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.star_rounded, color: Colors.white, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'قيّم الخدمة',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    ));
  }

  void _showRatingDialog(ComplaintDetailsController controller, {bool isUpdate = false}) {
    HapticFeedback.lightImpact();
    Get.dialog(
      RatingDialog(
        initialRating: isUpdate ? controller.rating.value?.rating ?? 0 : 0,
        initialFeedback: isUpdate ? controller.rating.value?.feedback : null,
        isUpdate: isUpdate,
        onSubmit: (rating, feedback) async {
          bool success;
          if (isUpdate) {
            success = await controller.updateRating(
              ratingValue: rating,
              feedback: feedback,
            );
          } else {
            success = await controller.submitRating(
              ratingValue: rating,
              feedback: feedback,
            );
          }
          if (success) Get.back();
        },
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
// LOADING & ERROR STATES
// ══════════════════════════════════════════════════════════════

class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(
        color: Color(0xFF2D3436),
        strokeWidth: 2,
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline_rounded, size: 64, color: Colors.grey[300]),
            const SizedBox(height: 16),
            const Text(
              'الشكوى غير موجودة',
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF2D3436),
              ),
            ),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: () => Get.back(),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF2D3436),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'رجوع',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}