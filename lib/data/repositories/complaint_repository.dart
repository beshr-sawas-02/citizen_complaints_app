import '../models/complaint_model.dart';
import '../providers/api_provider.dart';
import '../../utils/constants.dart';

class ComplaintRepository {
  final ApiProvider _apiProvider;

  ComplaintRepository(this._apiProvider);

  // Create Complaint
  Future<ComplaintModel> createComplaint({
    required String title,
    required String description,
    String? categoryId,
    String? location,
    String? priority,
  }) async {
    final data = {
      'title': title,
      'description': description,
    };

    if (categoryId != null) data['categoryId'] = categoryId;
    if (location != null) data['location'] = location;
    if (priority != null) data['priority'] = priority;

    final response = await _apiProvider.post(
      ApiEndpoints.complaints,
      data: data,
    );

    return ComplaintModel.fromJson(response.data);
  }

  // Get All Complaints (paginated)
  Future<ComplaintsResponse> getComplaints({
    int page = 1,
    int limit = 10,
    String? status,
    String? priority,
    String? categoryId,
    String? search,
    String sortBy = 'createdAt',
    String sortOrder = 'desc',
  }) async {
    final queryParams = {
      'page': page.toString(),
      'limit': limit.toString(),
      'sortBy': sortBy,
      'sortOrder': sortOrder,
    };

    if (status != null) queryParams['status'] = status;
    if (priority != null) queryParams['priority'] = priority;
    if (categoryId != null) queryParams['categoryId'] = categoryId;
    if (search != null) queryParams['search'] = search;

    final response = await _apiProvider.get(
      ApiEndpoints.complaints,
      queryParameters: queryParams,
    );

    return ComplaintsResponse.fromJson(response.data);
  }

  // Get My Complaints
  Future<ComplaintsResponse> getMyComplaints({
    int page = 1,
    int limit = 10,
    String? status,
    String? priority,
    String sortBy = 'createdAt',
    String sortOrder = 'desc',
  }) async {
    final queryParams = {
      'page': page.toString(),
      'limit': limit.toString(),
      'sortBy': sortBy,
      'sortOrder': sortOrder,
    };

    if (status != null) queryParams['status'] = status;
    if (priority != null) queryParams['priority'] = priority;

    final response = await _apiProvider.get(
      ApiEndpoints.myComplaints,
      queryParameters: queryParams,
    );

    return ComplaintsResponse.fromJson(response.data);
  }

  // Get Single Complaint
  Future<ComplaintModel> getComplaint(String id) async {
    final response = await _apiProvider.get(ApiEndpoints.complaintById(id));
    return ComplaintModel.fromJson(response.data);
  }

  // Update Complaint
  Future<ComplaintModel> updateComplaint({
    required String id,
    String? title,
    String? description,
    String? categoryId,
    String? location,
    String? priority,
  }) async {
    final data = <String, dynamic>{};

    if (title != null) data['title'] = title;
    if (description != null) data['description'] = description;
    if (categoryId != null) data['categoryId'] = categoryId;
    if (location != null) data['location'] = location;
    if (priority != null) data['priority'] = priority;

    final response = await _apiProvider.patch(
      ApiEndpoints.complaintById(id),
      data: data,
    );

    return ComplaintModel.fromJson(response.data);
  }

  // Delete Complaint
  Future<void> deleteComplaint(String id) async {
    await _apiProvider.delete(ApiEndpoints.complaintById(id));
  }

  // Upload Images to Complaint
  Future<ComplaintModel> uploadImages({
    required String complaintId,
    required List<String> filePaths,
  }) async {
    final response = await _apiProvider.uploadFiles(
      ApiEndpoints.uploadComplaintImages(complaintId),
      filePaths: filePaths,
      fieldName: 'images',
    );

    return ComplaintModel.fromJson(response.data);
  }

  // Delete Image from Complaint
  Future<ComplaintModel> deleteImage({
    required String complaintId,
    required String filename,
  }) async {
    final response = await _apiProvider.delete(
      ApiEndpoints.deleteComplaintImage(complaintId, filename),
    );

    return ComplaintModel.fromJson(response.data);
  }

  // Get Statistics
  Future<ComplaintStatistics> getStatistics() async {
    final response = await _apiProvider.get(ApiEndpoints.complaintStatistics);
    return ComplaintStatistics.fromJson(response.data);
  }
}