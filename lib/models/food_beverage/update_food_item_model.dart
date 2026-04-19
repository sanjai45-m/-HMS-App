import 'dart:convert';
import 'dart:io';

class UpdateFoodItemModel {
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
  final File? Image;
  final bool DeleteImage;

  UpdateFoodItemModel({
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
    required this.DeleteImage,
  });

  Map<String, dynamic> toJson() {
    return {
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
      'DeleteImage': DeleteImage,
    };
  }

  // For debugging - print the actual data being sent
  void printDebugInfo() {
    print('=== FOOD ITEM DEBUG INFO ===');
    print('FoodCategoryId: $foodCategoryId');
    print('FoodName: $foodName');
    print('FoodTypeIds (raw): $foodTypeIds');
    print('FoodTypeIds (JSON): ${json.encode(foodTypeIds)}');
    print('RestaurantTaxJson: $restaurantTaxJson');
    print('RoomServiceTaxes: $roomServiceTaxes');
    print('Image: ${Image?.path ?? 'null'}');
    print('DeleteImage: $DeleteImage');
    print('============================');
  }

  // Create a copyWith method for updates
  UpdateFoodItemModel copyWith({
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
    File? Image,
    bool? DeleteImage,
  }) {
    return UpdateFoodItemModel(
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
      DeleteImage: DeleteImage ?? this.DeleteImage,
    );
  }
}

class UpdateFoodItemResponseModel {
  final String message;
  final int foodItemId;

  UpdateFoodItemResponseModel({
    required this.message,
    required this.foodItemId,
  });

  factory UpdateFoodItemResponseModel.fromJson(Map<String, dynamic> json) {
    return UpdateFoodItemResponseModel(
      message: json['message'] ?? '',
      foodItemId: json['foodItemId'] ?? 0,
    );
  }
}
