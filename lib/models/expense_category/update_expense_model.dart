
class UpdateExpenseCategoryModel {
  final int expenseCategoryId;
  final String expenseCategoryName;
  final String categoryCode;
  final String description;
  final bool status;

  UpdateExpenseCategoryModel({
    required this.expenseCategoryId,
    required this.expenseCategoryName,
    required this.categoryCode,
    required this.description,
    required this.status,
  });

  Map<String, dynamic> toJson() {
    return {
      'expenseCategoryId': expenseCategoryId,
      'expenseCategoryName': expenseCategoryName,
      'categoryCode': categoryCode,
      'description': description,
      'status': status,
    };
  }

  factory UpdateExpenseCategoryModel.fromJson(Map<String, dynamic> json) {
    return UpdateExpenseCategoryModel(
      expenseCategoryId: json['expenseCategoryId'],
      expenseCategoryName: json['expenseCategoryName'],
      categoryCode: json['categoryCode'],
      description: json['description'],
      status: json['status'],
    );
  }
}