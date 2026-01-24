import 'category_model.dart';
import 'user_model.dart';

class ComplaintModel {
  final String id;
  final String complaintId;
  final dynamic userId;
  final dynamic categoryId;
  final String title;
  final String description;
  final String? location;
  final String status;
  final String priority;
  final List<ComplaintImage> images;
  final dynamic assignedTo;
  final DateTime? resolvedAt;
  final DateTime? closedAt;
  final bool isRead;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  ComplaintModel({
    required this.id,
    required this.complaintId,
    this.userId,
    this.categoryId,
    required this.title,
    required this.description,
    this.location,
    required this.status,
    required this.priority,
    this.images = const [],
    this.assignedTo,
    this.resolvedAt,
    this.closedAt,
    this.isRead = false,
    this.createdAt,
    this.updatedAt,
  });

  factory ComplaintModel.fromJson(Map<String, dynamic> json) {
    // Parse images
    List<ComplaintImage> imagesList = [];
    if (json['images'] != null) {
      if (json['images'] is List) {
        for (var img in json['images']) {
          if (img is String) {
            // ✅ الإصلاح: إذا كانت الصورة رابط نصي، نحطه في fileUrl
            imagesList.add(ComplaintImage(
              fileName: _extractFileName(img),
              fileUrl: img, // ✅ الرابط يروح هنا
            ));
          } else if (img is Map<String, dynamic>) {
            imagesList.add(ComplaintImage.fromJson(img));
          }
        }
      }
    }

    return ComplaintModel(
      id: json['_id'] ?? json['id'] ?? '',
      complaintId: json['complaintId'] ?? '',
      userId: json['userId'] is Map
          ? UserModel.fromJson(json['userId'])
          : json['userId'],
      categoryId: json['categoryId'] is Map
          ? CategoryModel.fromJson(json['categoryId'])
          : json['categoryId'],
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      location: json['location'],
      status: json['status'] ?? 'pending',
      priority: json['priority'] ?? 'medium',
      images: imagesList,
      assignedTo: json['assignedTo'] is Map
          ? UserModel.fromJson(json['assignedTo'])
          : json['assignedTo'],
      resolvedAt: json['resolvedAt'] != null
          ? DateTime.tryParse(json['resolvedAt'])
          : null,
      closedAt: json['closedAt'] != null
          ? DateTime.tryParse(json['closedAt'])
          : null,
      isRead: json['isRead'] ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'])
          : null,
    );
  }

  // استخراج اسم الملف من الرابط
  static String _extractFileName(String url) {
    try {
      final uri = Uri.parse(url);
      final pathSegments = uri.pathSegments;
      if (pathSegments.isNotEmpty) {
        return pathSegments.last;
      }
    } catch (_) {}
    return url;
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'complaintId': complaintId,
      'userId': userId is UserModel ? (userId as UserModel).id : userId,
      'categoryId': categoryId is CategoryModel
          ? (categoryId as CategoryModel).id
          : categoryId,
      'title': title,
      'description': description,
      'location': location,
      'status': status,
      'priority': priority,
      'images': images.map((e) => e.toJson()).toList(),
      'assignedTo': assignedTo is UserModel
          ? (assignedTo as UserModel).id
          : assignedTo,
      'resolvedAt': resolvedAt?.toIso8601String(),
      'closedAt': closedAt?.toIso8601String(),
      'isRead': isRead,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  // Getters for nested objects
  String get userName {
    if (userId is UserModel) {
      return (userId as UserModel).fullName;
    }
    return '';
  }

  String get categoryName {
    if (categoryId is CategoryModel) {
      return (categoryId as CategoryModel).complaintItem;
    }
    return '';
  }

  String get assignedToName {
    if (assignedTo is UserModel) {
      return (assignedTo as UserModel).fullName;
    }
    return '';
  }

  bool get isPending => status == 'pending';
  bool get isInProgress => status == 'in_progress';
  bool get isResolved => status == 'resolved';
  bool get isClosed => status == 'closed';

  ComplaintModel copyWith({
    String? id,
    String? complaintId,
    dynamic userId,
    dynamic categoryId,
    String? title,
    String? description,
    String? location,
    String? status,
    String? priority,
    List<ComplaintImage>? images,
    dynamic assignedTo,
    DateTime? resolvedAt,
    DateTime? closedAt,
    bool? isRead,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ComplaintModel(
      id: id ?? this.id,
      complaintId: complaintId ?? this.complaintId,
      userId: userId ?? this.userId,
      categoryId: categoryId ?? this.categoryId,
      title: title ?? this.title,
      description: description ?? this.description,
      location: location ?? this.location,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      images: images ?? this.images,
      assignedTo: assignedTo ?? this.assignedTo,
      resolvedAt: resolvedAt ?? this.resolvedAt,
      closedAt: closedAt ?? this.closedAt,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class ComplaintImage {
  final String fileName;
  final String fileUrl;

  ComplaintImage({
    required this.fileName,
    required this.fileUrl,
  });

  factory ComplaintImage.fromJson(Map<String, dynamic> json) {
    return ComplaintImage(
      fileName: json['fileName'] ?? '',
      fileUrl: json['fileUrl'] ?? json['url'] ?? '', // ✅ إضافة دعم لـ 'url' أيضاً
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fileName': fileName,
      'fileUrl': fileUrl,
    };
  }
}

class ComplaintsResponse {
  final List<ComplaintModel> complaints;
  final PaginationInfo pagination;

  ComplaintsResponse({
    required this.complaints,
    required this.pagination,
  });

  factory ComplaintsResponse.fromJson(Map<String, dynamic> json) {
    return ComplaintsResponse(
      complaints: (json['complaints'] as List?)
          ?.map((e) => ComplaintModel.fromJson(e))
          .toList() ??
          [],
      pagination: PaginationInfo.fromJson(json['pagination'] ?? {}),
    );
  }
}

class PaginationInfo {
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  PaginationInfo({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory PaginationInfo.fromJson(Map<String, dynamic> json) {
    return PaginationInfo(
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

class ComplaintStatistics {
  final int totalComplaints;
  final int unreadCount;
  final Map<String, int> byStatus;
  final Map<String, int> byPriority;

  ComplaintStatistics({
    required this.totalComplaints,
    required this.unreadCount,
    required this.byStatus,
    required this.byPriority,
  });

  factory ComplaintStatistics.fromJson(Map<String, dynamic> json) {
    return ComplaintStatistics(
      totalComplaints: json['totalComplaints'] ?? 0,
      unreadCount: json['unreadCount'] ?? 0,
      byStatus: Map<String, int>.from(json['byStatus'] ?? {}),
      byPriority: Map<String, int>.from(json['byPriority'] ?? {}),
    );
  }

  int get pendingCount => byStatus['pending'] ?? 0;
  int get inProgressCount => byStatus['in_progress'] ?? 0;
  int get resolvedCount => byStatus['resolved'] ?? 0;
  int get closedCount => byStatus['closed'] ?? 0;
}