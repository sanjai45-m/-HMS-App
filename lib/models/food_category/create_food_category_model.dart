class CreateFoodCategoryRequest {
  final String foodCategoryName;
  final int restaurantId;
  final String description;
  final String image;

  CreateFoodCategoryRequest({
    required this.foodCategoryName,
    required this.restaurantId,
    required this.description,
    required this.image,
  });

  Map<String, dynamic> toJson() {
    return {
      'FoodCategoryName': foodCategoryName,
      'RestaurantId': restaurantId,
      'Description': description,
      'Image': image,
    };
  }
}

class CreateFoodCategoryResponse {
  final String message;

  CreateFoodCategoryResponse({
    required this.message,
  });

  factory CreateFoodCategoryResponse.fromJson(Map<String, dynamic> json) {
    return CreateFoodCategoryResponse(
      message: json['message'] ?? '',
    );
  }
}