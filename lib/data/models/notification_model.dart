import 'user_model.dart';
import 'complaint_model.dart';

class NotificationModel {
  final String id;
  final dynamic userId;
  final dynamic complaintId;
  final String? file;
  final String message;
  final String type;
  final String oldStatus;
  final String newStatus;
  final dynamic assignedTo;
  final String? note;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  NotificationModel({
    required this.id,
    this.userId,
    this.complaintId,
    this.file,
    required this.message,
    required this.type,
    required this.oldStatus,
    required this.newStatus,
    this.assignedTo,
    this.note,
    this.createdAt,
    this.updatedAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['_id'] ?? json['id'] ?? '',
      userId: json['userId'] is Map
          ? UserModel.fromJson(json['userId'])
          : json['userId'],
      complaintId: json['complaintId'] is Map
          ? ComplaintModel.fromJson(json['complaintId'])
          : json['complaintId'],
      file: json['file'],
      message: json['message'] ?? '',
      type: json['type'] ?? 'status_update',
      oldStatus: json['oldStatus'] ?? 'pending',
      newStatus: json['newStatus'] ?? 'pending',
      assignedTo: json['assignedTo'] is Map
          ? UserModel.fromJson(json['assignedTo'])
          : json['assignedTo'],
      note: json['note'],
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'userId': userId is UserModel ? (userId as UserModel).id : userId,
      'complaintId': complaintId is ComplaintModel
          ? (complaintId as ComplaintModel).id
          : complaintId,
      'file': file,
      'message': message,
      'type': type,
      'oldStatus': oldStatus,
      'newStatus': newStatus,
      'assignedTo': assignedTo is UserModel
          ? (assignedTo as UserModel).id
          : assignedTo,
      'note': note,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  String get complaintNumber {
    if (complaintId is ComplaintModel) {
      return (complaintId as ComplaintModel).complaintId;
    }
    return '';
  }

  bool get isStatusUpdate => type == 'status_update';
  bool get isNewComment => type == 'new_comment';
}

class NotificationsResponse {
  final List<NotificationModel> notifications;
  final NotificationPagination pagination;

  NotificationsResponse({
    required this.notifications,
    required this.pagination,
  });

  factory NotificationsResponse.fromJson(Map<String, dynamic> json) {
    return NotificationsResponse(
      notifications: (json['notifications'] as List?)
          ?.map((e) => NotificationModel.fromJson(e))
          .toList() ??
          [],
      pagination: NotificationPagination.fromJson(json['pagination'] ?? {}),
    );
  }
}

class NotificationPagination {
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  NotificationPagination({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory NotificationPagination.fromJson(Map<String, dynamic> json) {
    return NotificationPagination(
      total: _parseInt(json['total']) ?? 0,
      page: _parseInt(json['page']) ?? 1,
      limit: _parseInt(json['limit']) ?? 10,
      totalPages: _parseInt(json['totalPages']) ?? 1,
    );
  }

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    if (value is double) return value.toInt();
    return null;
  }

  bool get hasMore => page < totalPages;
}

class NotificationStatistics {
  final int totalNotifications;
  final Map<String, int> byType;
  final Map<String, int> byStatus;

  NotificationStatistics({
    required this.totalNotifications,
    required this.byType,
    required this.byStatus,
  });

  factory NotificationStatistics.fromJson(Map<String, dynamic> json) {
    return NotificationStatistics(
      totalNotifications: json['totalNotifications'] ?? 0,
      byType: Map<String, int>.from(json['byType'] ?? {}),
      byStatus: Map<String, int>.from(json['byStatus'] ?? {}),
    );
  }
}