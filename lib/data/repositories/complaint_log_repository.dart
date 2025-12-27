import '../models/complaint_log_model.dart';
import '../providers/api_provider.dart';
import '../../utils/constants.dart';

class ComplaintLogRepository {
  final ApiProvider _apiProvider;

  ComplaintLogRepository(this._apiProvider);

  // Get All Logs
  Future<ComplaintLogsResponse> getLogs({
    int page = 1,
    int limit = 10,
    String? complaintId,
    String? actionType,
    String sortBy = 'createdAt',
    String sortOrder = 'desc',
  }) async {
    final queryParams = {
      'page': page.toString(),
      'limit': limit.toString(),
      'sortBy': sortBy,
      'sortOrder': sortOrder,
    };

    if (complaintId != null) queryParams['complaintId'] = complaintId;
    if (actionType != null) queryParams['actionType'] = actionType;

    final response = await _apiProvider.get(
      ApiEndpoints.complaintLogs,
      queryParameters: queryParams,
    );

    return ComplaintLogsResponse.fromJson(response.data);
  }

  // Get Single Log
  Future<ComplaintLogModel> getLog(String id) async {
    final response = await _apiProvider.get(ApiEndpoints.logById(id));
    return ComplaintLogModel.fromJson(response.data);
  }

  // Get Logs by Complaint
  Future<List<ComplaintLogModel>> getLogsByComplaint(String complaintId) async {
    final response =
    await _apiProvider.get(ApiEndpoints.logsByComplaint(complaintId));

    if (response.data is List) {
      return (response.data as List)
          .map((e) => ComplaintLogModel.fromJson(e))
          .toList();
    }

    return [];
  }

  // Get Activity Timeline
  Future<List<ComplaintLogModel>> getTimeline(String complaintId) async {
    final response = await _apiProvider.get(ApiEndpoints.timeline(complaintId));

    if (response.data is List) {
      return (response.data as List)
          .map((e) => ComplaintLogModel.fromJson(e))
          .toList();
    }

    return [];
  }

  // Get Logs by User
  Future<ComplaintLogsResponse> getLogsByUser(
      String userId, {
        int page = 1,
        int limit = 10,
        String sortBy = 'createdAt',
        String sortOrder = 'desc',
      }) async {
    final queryParams = {
      'page': page.toString(),
      'limit': limit.toString(),
      'sortBy': sortBy,
      'sortOrder': sortOrder,
    };

    final response = await _apiProvider.get(
      ApiEndpoints.logsByUser(userId),
      queryParameters: queryParams,
    );

    return ComplaintLogsResponse.fromJson(response.data);
  }
}