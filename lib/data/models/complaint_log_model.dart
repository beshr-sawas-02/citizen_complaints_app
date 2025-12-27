import 'user_model.dart';
import 'complaint_model.dart';

class ComplaintLogModel {
  final String id;
  final dynamic complaintId;
  final dynamic actionBy;
  final String actionType;
  final String description;
  final DateTime? createdAt;

  ComplaintLogModel({
    required this.id,
    this.complaintId,
    this.actionBy,
    required this.actionType,
    required this.description,
    this.createdAt,
  });

  factory ComplaintLogModel.fromJson(Map<String, dynamic> json) {
    return ComplaintLogModel(
      id: json['_id'] ?? json['id'] ?? '',
      complaintId: json['complaintId'] is Map
          ? ComplaintModel.fromJson(json['complaintId'])
          : json['complaintId'],
      actionBy: json['actionBy'] is Map
          ? UserModel.fromJson(json['actionBy'])
          : json['actionBy'],
      actionType: json['actionType'] ?? '',
      description: json['description'] ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'complaintId': complaintId is ComplaintModel
          ? (complaintId as ComplaintModel).id
          : complaintId,
      'actionBy': actionBy is UserModel
          ? (actionBy as UserModel).id
          : actionBy,
      'actionType': actionType,
      'description': description,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  String get actionByName {
    if (actionBy is UserModel) {
      return (actionBy as UserModel).fullName;
    }
    return '';
  }

  String get complaintNumber {
    if (complaintId is ComplaintModel) {
      return (complaintId as ComplaintModel).complaintId;
    }
    return '';
  }
}

class ComplaintLogsResponse {
  final List<ComplaintLogModel> logs;
  final LogPagination pagination;

  ComplaintLogsResponse({
    required this.logs,
    required this.pagination,
  });

  factory ComplaintLogsResponse.fromJson(Map<String, dynamic> json) {
    return ComplaintLogsResponse(
      logs: (json['logs'] as List?)
          ?.map((e) => ComplaintLogModel.fromJson(e))
          .toList() ??
          [],
      pagination: LogPagination.fromJson(json['pagination'] ?? {}),
    );
  }
}

class LogPagination {
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  LogPagination({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory LogPagination.fromJson(Map<String, dynamic> json) {
    return LogPagination(
      total: json['total'] ?? 0,
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 10,
      totalPages: json['totalPages'] ?? 1,
    );
  }

  bool get hasMore => page < totalPages;
}