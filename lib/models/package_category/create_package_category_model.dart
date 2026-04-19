class CreatePackageCategoryRequest {
  final String packageCategoryName;
  final String description;
  final int branchId;

  CreatePackageCategoryRequest({
    required this.packageCategoryName,
    required this.description,
    required this.branchId,
  });

  Map<String, dynamic> toJson() {
    return {
      'packageCategoryName': packageCategoryName,
      'description': description,
      'branchId': branchId,
    };
  }
}

class CreatePackageCategoryResponse {
  final String message;

  CreatePackageCategoryResponse({
    required this.message,
  });

  factory CreatePackageCategoryResponse.fromJson(Map<String, dynamic> json) {
    return CreatePackageCategoryResponse(
      message: json['message'] ?? '',
    );
  }
}