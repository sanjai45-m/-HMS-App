// payroll/category/create_category_model.dart
class UpdateCategoryModel {
  final int serviceCategoryId;
  final String serviceCategoryName;
  final String description;
  final int branchId;
  final bool status;

  UpdateCategoryModel({
    required this.serviceCategoryId,
    required this.serviceCategoryName,
    required this.description,
    required this.branchId,
    required this.status,
  });

  Map<String, dynamic> toJson() {
    return {
      'serviceCategoryId': serviceCategoryId,
      'serviceCategoryName': serviceCategoryName,
      'description': description,
      'branchId': branchId,
      'status': status,
    };
  }

  @override
  String toString() {
    return 'UpdateCategoryModel('
        'serviceCategoryId: $serviceCategoryId, serviceCategoryName: $serviceCategoryName, description: $description, branchId: $branchId, status: $status)';
  }
}
