import '../models/category_model.dart';
import '../providers/api_provider.dart';
import '../../utils/constants.dart';

class CategoryRepository {
  final ApiProvider _apiProvider;

  CategoryRepository(this._apiProvider);

  // Get All Categories (paginated)
  Future<CategoriesResponse> getCategories({
    int page = 1,
    int limit = 10,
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

    if (search != null) queryParams['search'] = search;

    final response = await _apiProvider.get(
      ApiEndpoints.categories,
      queryParameters: queryParams,
    );

    return CategoriesResponse.fromJson(response.data);
  }

  // Get Categories List (simple - for dropdowns)
  Future<List<CategoryModel>> getCategoriesList() async {
    final response = await _apiProvider.get(ApiEndpoints.categoriesList);

    if (response.data is List) {
      return (response.data as List)
          .map((e) => CategoryModel.fromJson(e))
          .toList();
    }

    return [];
  }

  // Get Single Category
  Future<CategoryModel> getCategory(String id) async {
    final response = await _apiProvider.get(ApiEndpoints.categoryById(id));
    return CategoryModel.fromJson(response.data);
  }

  // Get Category by Name
  Future<CategoryModel> getCategoryByName(String name) async {
    final response = await _apiProvider.get(ApiEndpoints.categoryByName(name));
    return CategoryModel.fromJson(response.data);
  }

  // Check if Category Exists
  Future<bool> categoryExists(String name) async {
    final response = await _apiProvider.get('/complaint-categories/exists/$name');
    return response.data['exists'] ?? false;
  }
}