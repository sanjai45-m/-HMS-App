// models/food/create_food_item_model.dart
import 'dart:convert';
import 'package:image_picker/image_picker.dart';

class CreateFoodItemModel {
  final int restaurantId;
  final int foodCategoryId;
  final String foodName;
  final double kcal;
  final double price;
  final String description;
  final bool isVeg;
  final bool isActive;
  final List<int> foodTypeIds;
  final String restaurantTaxJson;
  final String roomServiceTaxes;
  final XFile? Image;

  CreateFoodItemModel({
    required this.restaurantId,
    required this.foodCategoryId,
    required this.foodName,
    required this.kcal,
    required this.price,
    required this.description,
    required this.isVeg,
    required this.isActive,
    required this.foodTypeIds,
    required this.restaurantTaxJson,
    required this.roomServiceTaxes,
    required this.Image,
  });

  Map<String, dynamic> toJson() {
    return {
      'RestaurantId': restaurantId,
      'FoodCategoryId': foodCategoryId,
      'FoodName': foodName,
      'Kcal': kcal,
      'Price': price,
      'Description': description,
      'IsVeg': isVeg,
      'IsActive': isActive,
      'FoodTypeIds': foodTypeIds,
      'RestaurantTaxJson': restaurantTaxJson,
      'RoomServiceTaxes': roomServiceTaxes,
      'Image': Image,
    };
  }

  // For debugging - print the actual data being sent
  void printDebugInfo() {
    print('=== FOOD ITEM DEBUG INFO ===');
    print('RestaurantId: $restaurantId');
    print('FoodCategoryId: $foodCategoryId');
    print('FoodName: $foodName');
    print('FoodTypeIds (raw): $foodTypeIds');
    print('FoodTypeIds (JSON): ${json.encode(foodTypeIds)}');
    print('RestaurantTaxJson: $restaurantTaxJson');
    print('RoomServiceTaxes: $roomServiceTaxes');
    print('============================');
  }

  // Create a copyWith method for updates
  CreateFoodItemModel copyWith({
    int? restaurantId,
    int? foodCategoryId,
    String? foodName,
    double? kcal,
    double? price,
    String? description,
    bool? isVeg,
    bool? isActive,
    List<int>? foodTypeIds,
    String? restaurantTaxJson,
    String? roomServiceTaxes,
    XFile? Image,
  }) {
    return CreateFoodItemModel(
      restaurantId: restaurantId ?? this.restaurantId,
      foodCategoryId: foodCategoryId ?? this.foodCategoryId,
      foodName: foodName ?? this.foodName,
      kcal: kcal ?? this.kcal,
      price: price ?? this.price,
      description: description ?? this.description,
      isVeg: isVeg ?? this.isVeg,
      isActive: isActive ?? this.isActive,
      foodTypeIds: foodTypeIds ?? this.foodTypeIds,
      restaurantTaxJson: restaurantTaxJson ?? this.restaurantTaxJson,
      roomServiceTaxes: roomServiceTaxes ?? this.roomServiceTaxes,
      Image: Image ?? this.Image,
    );
  }
}

class CreateFoodItemResponseModel {
  final String message;
  final int foodItemId;

  CreateFoodItemResponseModel({
    required this.message,
    required this.foodItemId,
  });

  factory CreateFoodItemResponseModel.fromJson(Map<String, dynamic> json) {
    return CreateFoodItemResponseModel(
      message: json['message'] ?? '',
      foodItemId: json['foodItemId'] ?? 0,
    );
  }
}
