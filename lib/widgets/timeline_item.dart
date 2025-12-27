import 'package:flutter/material.dart';
import '../data/models/complaint_log_model.dart';
import '../utils/app_colors.dart';
import '../utils/helpers.dart';

class TimelineItem extends StatelessWidget {
  final ComplaintLogModel log;
  final bool isLast;

  const TimelineItem({
    super.key,
    required this.log,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline indicator
          Column(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: _getActionColor(),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.white,
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: _getActionColor().withOpacity(0.3),
                      blurRadius: 4,
                    ),
                  ],
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: AppColors.greyLight,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 16),

          // Content
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Action Type
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: _getActionColor().withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          _getActionLabel(),
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: _getActionColor(),
                          ),
                        ),
                      ),
                      Text(
                        Helpers.formatTimeAgo(log.createdAt),
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 10,
                          color: AppColors.greyMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Description
                  Text(
                    log.description,
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 13,
                      color: AppColors.greyDark,
                      height: 1.4,
                    ),
                  ),

                  // Action By
                  if (log.actionByName.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.person_outline,
                          size: 14,
                          color: AppColors.greyMedium,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          log.actionByName,
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 11,
                            color: AppColors.greyMedium,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getActionColor() {
    switch (log.actionType.toLowerCase()) {
      case 'status_change':
        return AppColors.info;
      case 'assignment':
        return AppColors.warning;
      case 'upload_images':
        return AppColors.success;
      default:
        return AppColors.navy;
    }
  }

  String _getActionLabel() {
    switch (log.actionType.toLowerCase()) {
      case 'status_change':
        return 'تحديث الحالة';
      case 'assignment':
        return 'تعيين';
      case 'upload_images':
        return 'رفع صور';
      default:
        return 'إجراء';
    }
  }
}