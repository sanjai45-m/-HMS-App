import 'food_category_model.dart';

class FoodCategoryResponse {
  String message;
  FoodCategoryData data;

  FoodCategoryResponse({
    required this.message,
    required this.data,
  });

  factory FoodCategoryResponse.fromJson(Map<String, dynamic> json) {
    return FoodCategoryResponse(
      message: json['message'] ?? '',
      data: FoodCategoryData.fromJson(json['data']),
    );
  }
}

class FoodCategoryData {
  List<FoodCategoryModel> categories;
  PaginationInfo pagination;

  FoodCategoryData({
    required this.categories,
    required this.pagination,
  });

  factory FoodCategoryData.fromJson(Map<String, dynamic> json) {
    return FoodCategoryData(
      categories: (json['categories'] as List)
          .map((e) => FoodCategoryModel.fromJson(e))
          .toList(),
      pagination: PaginationInfo.fromJson(json['pagination']),
    );
  }
}

class PaginationInfo {
  int total;
  int page;
  int limit;
  int totalPages;

  PaginationInfo({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory PaginationInfo.fromJson(Map<String, dynamic> json) {
    return PaginationInfo(
      total: json['total'] ?? 0,
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 100,
      totalPages: json['totalPages'] ?? 1,
    );
  }
}