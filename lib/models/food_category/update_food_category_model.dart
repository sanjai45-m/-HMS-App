import 'dart:io';

class UpdateFoodCategoryModel {
  final int foodCategoryId;
  final String foodCategoryName;
  final int restaurantId;
  final String description;
  final bool status;
  final File? image;

  UpdateFoodCategoryModel({
    required this.foodCategoryId,
    required this.foodCategoryName,
    required this.restaurantId,
    required this.description,
    required this.status,
    this.image,
  });

  Map<String, dynamic> toJson() {
    return {
      'foodCategoryId': foodCategoryId,
      'foodCategoryName': foodCategoryName,
      'restaurantId': restaurantId,
      'description': description,
      'status': status,
    };
  }
}