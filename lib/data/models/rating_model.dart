import 'user_model.dart';
import 'complaint_model.dart';

class RatingModel {
  final String id;
  final dynamic complaintId;
  final dynamic userId;
  final int rating;
  final String? feedback;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  RatingModel({
    required this.id,
    this.complaintId,
    this.userId,
    required this.rating,
    this.feedback,
    this.createdAt,
    this.updatedAt,
  });

  factory RatingModel.fromJson(Map<String, dynamic> json) {
    return RatingModel(
      id: json['_id'] ?? json['id'] ?? '',
      complaintId: json['complaintId'] is Map
          ? ComplaintModel.fromJson(json['complaintId'])
          : json['complaintId'],
      userId: json['userId'] is Map
          ? UserModel.fromJson(json['userId'])
          : json['userId'],
      rating: json['rating'] ?? 0,
      feedback: json['feedback'],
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
      'complaintId': complaintId is ComplaintModel
          ? (complaintId as ComplaintModel).id
          : complaintId,
      'userId': userId is UserModel ? (userId as UserModel).id : userId,
      'rating': rating,
      'feedback': feedback,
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
}

class RatingsResponse {
  final List<RatingModel> ratings;
  final RatingPagination pagination;

  RatingsResponse({
    required this.ratings,
    required this.pagination,
  });

  factory RatingsResponse.fromJson(Map<String, dynamic> json) {
    return RatingsResponse(
      ratings: (json['ratings'] as List?)
          ?.map((e) => RatingModel.fromJson(e))
          .toList() ??
          [],
      pagination: RatingPagination.fromJson(json['pagination'] ?? {}),
    );
  }
}

class RatingPagination {
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  RatingPagination({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory RatingPagination.fromJson(Map<String, dynamic> json) {
    return RatingPagination(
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

class RatingStatistics {
  final int totalRatings;
  final double averageRating;
  final Map<String, int> ratingDistribution;

  RatingStatistics({
    required this.totalRatings,
    required this.averageRating,
    required this.ratingDistribution,
  });

  factory RatingStatistics.fromJson(Map<String, dynamic> json) {
    return RatingStatistics(
      totalRatings: json['totalRatings'] ?? 0,
      averageRating: (json['averageRating'] ?? 0).toDouble(),
      ratingDistribution: Map<String, int>.from(json['ratingDistribution'] ?? {}),
    );
  }
}