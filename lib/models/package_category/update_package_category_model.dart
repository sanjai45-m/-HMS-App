class UpdatePackageCategoryRequest {
  final int packageCategoryId;
  final String packageCategoryName;
  final String description;
  final int branchId;
  final bool status;

  UpdatePackageCategoryRequest({
    required this.packageCategoryId,
    required this.packageCategoryName,
    required this.description,
    required this.branchId,
    required this.status,
  });

  Map<String, dynamic> toJson() {
    return {
      'packageCategoryId': packageCategoryId,
      'packageCategoryName': packageCategoryName,
      'description': description,
      'branchId': branchId,
      'status': status,
    };
  }
}

class UpdatePackageCategoryResponse {
  final String message;

  UpdatePackageCategoryResponse({
    required this.message,
  });

  factory UpdatePackageCategoryResponse.fromJson(Map<String, dynamic> json) {
    return UpdatePackageCategoryResponse(
      message: json['message'] ?? '',
    );
  }
}