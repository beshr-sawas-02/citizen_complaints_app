import '../models/rating_model.dart';
import '../providers/api_provider.dart';
import '../../utils/constants.dart';

class RatingRepository {
  final ApiProvider _apiProvider;

  RatingRepository(this._apiProvider);

  // Create Rating
  Future<RatingModel> createRating({
    required String complaintId,
    required int rating,
    String? feedback,
  }) async {
    final data = {
      'complaintId': complaintId,
      'rating': rating,
    };

    if (feedback != null) data['feedback'] = feedback;

    final response = await _apiProvider.post(
      ApiEndpoints.ratings,
      data: data,
    );

    return RatingModel.fromJson(response.data);
  }

  // Get All Ratings
  Future<RatingsResponse> getRatings({
    int page = 1,
    int limit = 10,
    int? rating,
    int? minRating,
    int? maxRating,
    String sortBy = 'createdAt',
    String sortOrder = 'desc',
  }) async {
    final queryParams = {
      'page': page.toString(),
      'limit': limit.toString(),
      'sortBy': sortBy,
      'sortOrder': sortOrder,
    };

    if (rating != null) queryParams['rating'] = rating.toString();
    if (minRating != null) queryParams['minRating'] = minRating.toString();
    if (maxRating != null) queryParams['maxRating'] = maxRating.toString();

    final response = await _apiProvider.get(
      ApiEndpoints.ratings,
      queryParameters: queryParams,
    );

    return RatingsResponse.fromJson(response.data);
  }

  // Get My Ratings
  Future<RatingsResponse> getMyRatings({
    int page = 1,
    int limit = 10,
    int? rating,
    String sortBy = 'createdAt',
    String sortOrder = 'desc',
  }) async {
    final queryParams = {
      'page': page.toString(),
      'limit': limit.toString(),
      'sortBy': sortBy,
      'sortOrder': sortOrder,
    };

    if (rating != null) queryParams['rating'] = rating.toString();

    final response = await _apiProvider.get(
      ApiEndpoints.myRatings,
      queryParameters: queryParams,
    );

    return RatingsResponse.fromJson(response.data);
  }

  // Get Single Rating
  Future<RatingModel> getRating(String id) async {
    final response = await _apiProvider.get(ApiEndpoints.ratingById(id));
    return RatingModel.fromJson(response.data);
  }

  // Get Rating by Complaint
  Future<RatingModel?> getRatingByComplaint(String complaintId) async {
    try {
      final response =
      await _apiProvider.get(ApiEndpoints.ratingByComplaint(complaintId));
      if (response.data != null) {
        return RatingModel.fromJson(response.data);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Get Average Rating by Complaint
  Future<double> getAverageRating(String complaintId) async {
    final response =
    await _apiProvider.get(ApiEndpoints.averageRating(complaintId));
    return (response.data ?? 0).toDouble();
  }

  // Check if User Rated Complaint
  Future<bool> hasUserRated(String complaintId) async {
    final response = await _apiProvider.get(ApiEndpoints.checkRated(complaintId));
    final data = response.data;

    // Handle different response types
    if (data is bool) {
      return data;
    } else if (data is String) {
      return data.toLowerCase() == 'true';
    } else if (data is Map && data.containsKey('rated')) {
      return data['rated'] == true;
    }
    return false;
  }

  // Update Rating
  Future<RatingModel> updateRating({
    required String id,
    int? rating,
    String? feedback,
  }) async {
    final data = <String, dynamic>{};

    if (rating != null) data['rating'] = rating;
    if (feedback != null) data['feedback'] = feedback;

    final response = await _apiProvider.patch(
      ApiEndpoints.ratingById(id),
      data: data,
    );

    return RatingModel.fromJson(response.data);
  }

  // Delete Rating
  Future<void> deleteRating(String id) async {
    await _apiProvider.delete(ApiEndpoints.ratingById(id));
  }

  // Get Statistics
  Future<RatingStatistics> getStatistics() async {
    final response = await _apiProvider.get(ApiEndpoints.ratingStatistics);
    return RatingStatistics.fromJson(response.data);
  }
}