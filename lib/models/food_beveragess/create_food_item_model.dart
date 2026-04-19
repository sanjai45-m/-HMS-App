// // models/food/create_food_item_model.dart
// class CreateFoodItemModel {
//   final int restaurantId;
//   final int foodCategoryId;
//   final String foodName;
//   final double kcal;
//   final double price;
//   final String description;
//   final bool isVeg;
//   final bool isActive;
//   final List<int> foodTypeIds;
//   final String restaurantTaxJson;
//   final String roomServiceTaxes;
//
//   CreateFoodItemModel({
//     required this.restaurantId,
//     required this.foodCategoryId,
//     required this.foodName,
//     required this.kcal,
//     required this.price,
//     required this.description,
//     required this.isVeg,
//     required this.isActive,
//     required this.foodTypeIds,
//     required this.restaurantTaxJson,
//     required this.roomServiceTaxes,
//   });
//
//   Map<String, dynamic> toJson() {
//     return {
//       'RestaurantId': restaurantId,
//       'FoodCategoryId': foodCategoryId,
//       'FoodName': foodName,
//       'Kcal': kcal,
//       'Price': price,
//       'Description': description,
//       'IsVeg': isVeg,
//       'IsActive': isActive,
//       'FoodTypeIds': foodTypeIds.join(','), // Convert list to comma-separated string
//       'RestaurantTaxJson': restaurantTaxJson,
//       'RoomServiceTaxes': roomServiceTaxes,
//     };
//   }
//
//   // If you need to handle file uploads, you might need this method
//   Map<String, String> toFormData() {
//     return {
//       'RestaurantId': restaurantId.toString(),
//       'FoodCategoryId': foodCategoryId.toString(),
//       'FoodName': foodName,
//       'Kcal': kcal.toString(),
//       'Price': price.toString(),
//       'Description': description,
//       'IsVeg': isVeg.toString(),
//       'IsActive': isActive.toString(),
//       'FoodTypeIds': foodTypeIds.join(','),
//       'RestaurantTaxJson': restaurantTaxJson,
//       'RoomServiceTaxes': roomServiceTaxes,
//     };
//   }
// }
//
// class CreateFoodItemResponseModel {
//   final String message;
//   final int foodItemId;
//
//   CreateFoodItemResponseModel({
//     required this.message,
//     required this.foodItemId,
//   });
//
//   factory CreateFoodItemResponseModel.fromJson(Map<String, dynamic> json) {
//     return CreateFoodItemResponseModel(
//       message: json['message'] ?? '',
//       foodItemId: json['foodItemId'] ?? 0,
//     );
//   }
// }