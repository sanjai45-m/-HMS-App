// class FoodBeverageModel {
//   String imageAsset;
//   String name;
//   String category;
//   double price;
//   double discountedPrice;
//   String hotelName;
//   String status;
//   double discountPercent;
//   int quantity;
//   bool selected;
//
//   FoodBeverageModel({
//     required this.imageAsset,
//     required this.name,
//     required this.category,
//     required this.price,
//     required this.hotelName,
//     required this.status,
//     this.discountPercent = 0,
//     this.quantity = 0,
//     this.selected = false,
//   }) : discountedPrice = price;
//
//   void updateDiscount(double percent) {
//     discountPercent = percent;
//     discountedPrice = price - (price * (percent / 100));
//     if (discountedPrice < 0) discountedPrice = 0;
//   }
//
//   void updateQty(int qty) {
//     quantity = qty;
//   }
//
//   void reset() {
//     discountPercent = 0;
//     discountedPrice = price;
//     quantity = 0;
//     selected = false;
//   }
// }
//
//
//
// // models/food_beverage/food_beverage_model.dart
//
// // class FoodBeverageResponse {
// //   final String message;
// //   final FoodBeverageData? data;
// //
// //   FoodBeverageResponse({
// //     required this.message,
// //     this.data,
// //   });
// //
// //   factory FoodBeverageResponse.fromJson(Map<String, dynamic> json) {
// //     return FoodBeverageResponse(
// //       message: json['message'] ?? '',
// //       data: json['data'] != null ? FoodBeverageData.fromJson(json['data']) : null,
// //     );
// //   }
// // }
// //
// // class FoodBeverageData {
// //   final List<FoodBeverage> foodItem;
// //   final Pagination pagination;
// //
// //   FoodBeverageData({
// //     required this.foodItem,
// //     required this.pagination,
// //   });
// //
// //   factory FoodBeverageData.fromJson(Map<String, dynamic> json) {
// //     return FoodBeverageData(
// //       foodItem: (json['foodItem'] as List? ?? [])
// //           .map((item) => FoodBeverage.fromJson(item))
// //           .toList(),
// //       pagination: Pagination.fromJson(json['pagination']),
// //     );
// //   }
// // }
// //
// // class FoodBeverage {
// //   final int foodBeverageId;
// //   final String foodName;
// //   final double price;
// //   final int quantity;
// //   final double discountPercentage;
// //   final double discountedPrice;
// //   final double priceAfterTax;
// //   final double servicePrice;
// //   final double kcal;
// //   final bool isVeg;
// //   final String? imageUrl;
// //   final String description;
// //   final bool isActive;
// //   final String createdDate;
// //   final String updatedDate;
// //   final Restaurant restaurant;
// //   final Category category;
// //   final List<FoodType> foodTypes;
// //   final List<TaxMapping> taxMappings;
// //   final List<ServiceTaxMapping> serviceTaxMappings;
// //
// //   FoodBeverage({
// //     required this.foodBeverageId,
// //     required this.foodName,
// //     required this.price,
// //     required this.quantity,
// //     required this.discountPercentage,
// //     required this.discountedPrice,
// //     required this.priceAfterTax,
// //     required this.servicePrice,
// //     required this.kcal,
// //     required this.isVeg,
// //     this.imageUrl,
// //     required this.description,
// //     required this.isActive,
// //     required this.createdDate,
// //     required this.updatedDate,
// //     required this.restaurant,
// //     required this.category,
// //     required this.foodTypes,
// //     required this.taxMappings,
// //     required this.serviceTaxMappings,
// //   });
// //
// //   factory FoodBeverage.fromJson(Map<String, dynamic> json) {
// //     return FoodBeverage(
// //       foodBeverageId: json['foodBeverageId'] ?? 0,
// //       foodName: json['foodName'] ?? '',
// //       price: (json['price'] ?? 0.0).toDouble(),
// //       quantity: json['quantity'] ?? 0,
// //       discountPercentage: (json['discountPercentage'] ?? 0.0).toDouble(),
// //       discountedPrice: (json['discountedPrice'] ?? 0.0).toDouble(),
// //       priceAfterTax: (json['priceAfterTax'] ?? 0.0).toDouble(),
// //       servicePrice: (json['servicePrice'] ?? 0.0).toDouble(),
// //       kcal: (json['kcal'] ?? 0.0).toDouble(),
// //       isVeg: json['isVeg'] ?? false,
// //       imageUrl: json['imageUrl'],
// //       description: json['description'] ?? '',
// //       isActive: json['isActive'] ?? false,
// //       createdDate: json['createdDate'] ?? '',
// //       updatedDate: json['updatedDate'] ?? '',
// //       restaurant: Restaurant.fromJson(json['restaurant']),
// //       category: Category.fromJson(json['category']),
// //       foodTypes: (json['foodTypes'] as List? ?? [])
// //           .map((item) => FoodType.fromJson(item))
// //           .toList(),
// //       taxMappings: (json['taxMappings'] as List? ?? [])
// //           .map((item) => TaxMapping.fromJson(item))
// //           .toList(),
// //       serviceTaxMappings: (json['serviceTaxMappings'] as List? ?? [])
// //           .map((item) => ServiceTaxMapping.fromJson(item))
// //           .toList(),
// //     );
// //   }
// //
// //   // Convert to UI model
// //   FoodBeverageModel toFoodBeverageModel() {
// //     return FoodBeverageModel(
// //       imageAsset: imageUrl ?? 'assets/images/sample.png',
// //       name: foodName,
// //       category: category.foodCategoryName,
// //       price: price,
// //       hotelName: restaurant.restaurantName,
// //       status: isActive ? "Active" : "Inactive",
// //       discountPercent: discountPercentage,
// //       quantity: quantity,
// //       discountedPrice: discountedPrice,
// //       foodBeverageId: foodBeverageId,
// //       isVeg: isVeg,
// //       description: description,
// //       kcal: kcal,
// //       createdDate: createdDate,
// //       updatedDate: updatedDate,
// //     );
// //   }
// // }
// //
// // class Restaurant {
// //   final int restaurantId;
// //   final String restaurantName;
// //   final String mobileNumber;
// //   final String email;
// //   final String? description;
// //   final int branchId;
// //   final String branchName;
// //   final bool hasRoomService;
// //   final String openingTime;
// //   final String closingTime;
// //   final String? breakfastStart;
// //   final String? breakfastEnd;
// //   final String? lunchStart;
// //   final String? lunchEnd;
// //   final String? dinnerStart;
// //   final String? dinnerEnd;
// //   final bool hasBuffet;
// //   final String? buffetStart;
// //   final String? buffetEnd;
// //   final bool status;
// //
// //   Restaurant({
// //     required this.restaurantId,
// //     required this.restaurantName,
// //     required this.mobileNumber,
// //     required this.email,
// //     this.description,
// //     required this.branchId,
// //     required this.branchName,
// //     required this.hasRoomService,
// //     required this.openingTime,
// //     required this.closingTime,
// //     this.breakfastStart,
// //     this.breakfastEnd,
// //     this.lunchStart,
// //     this.lunchEnd,
// //     this.dinnerStart,
// //     this.dinnerEnd,
// //     required this.hasBuffet,
// //     this.buffetStart,
// //     this.buffetEnd,
// //     required this.status,
// //   });
// //
// //   factory Restaurant.fromJson(Map<String, dynamic> json) {
// //     return Restaurant(
// //       restaurantId: json['restaurantId'] ?? 0,
// //       restaurantName: json['restaurantName'] ?? '',
// //       mobileNumber: json['mobileNumber'] ?? '',
// //       email: json['email'] ?? '',
// //       description: json['description'],
// //       branchId: json['branchId'] ?? 0,
// //       branchName: json['branchName'] ?? '',
// //       hasRoomService: json['hasRoomService'] ?? false,
// //       openingTime: json['openingTime'] ?? '',
// //       closingTime: json['closingTime'] ?? '',
// //       breakfastStart: json['breakfastStart'],
// //       breakfastEnd: json['breakfastEnd'],
// //       lunchStart: json['lunchStart'],
// //       lunchEnd: json['lunchEnd'],
// //       dinnerStart: json['dinnerStart'],
// //       dinnerEnd: json['dinnerEnd'],
// //       hasBuffet: json['hasBuffet'] ?? false,
// //       buffetStart: json['buffetStart'],
// //       buffetEnd: json['buffetEnd'],
// //       status: json['status'] ?? false,
// //     );
// //   }
// // }
// //
// // class Category {
// //   final int foodCategoryId;
// //   final String foodCategoryName;
// //   final String description;
// //   final String imageUrl;
// //   final bool status;
// //
// //   Category({
// //     required this.foodCategoryId,
// //     required this.foodCategoryName,
// //     required this.description,
// //     required this.imageUrl,
// //     required this.status,
// //   });
// //
// //   factory Category.fromJson(Map<String, dynamic> json) {
// //     return Category(
// //       foodCategoryId: json['foodCategoryId'] ?? 0,
// //       foodCategoryName: json['foodCategoryName'] ?? '',
// //       description: json['description'] ?? '',
// //       imageUrl: json['imageUrl'] ?? '',
// //       status: json['status'] ?? false,
// //     );
// //   }
// // }
// //
// // class FoodType {
// //   final int foodBeverageTypeMappingId;
// //   final int foodTypeId;
// //   final String foodTypeName;
// //   final String description;
// //
// //   FoodType({
// //     required this.foodBeverageTypeMappingId,
// //     required this.foodTypeId,
// //     required this.foodTypeName,
// //     required this.description,
// //   });
// //
// //   factory FoodType.fromJson(Map<String, dynamic> json) {
// //     return FoodType(
// //       foodBeverageTypeMappingId: json['foodBeverageTypeMappingId'] ?? 0,
// //       foodTypeId: json['foodTypeId'] ?? 0,
// //       foodTypeName: json['foodTypeName'] ?? '',
// //       description: json['description'] ?? '',
// //     );
// //   }
// // }
// //
// // class TaxMapping {
// //   final int foodBeverageRestaurantTaxMappingId;
// //   final int foodBeverageId;
// //   final int taxId;
// //   final String taxName;
// //   final double percentage;
// //   final bool isActive;
// //   final String createdDate;
// //   final String? updatedDate;
// //
// //   TaxMapping({
// //     required this.foodBeverageRestaurantTaxMappingId,
// //     required this.foodBeverageId,
// //     required this.taxId,
// //     required this.taxName,
// //     required this.percentage,
// //     required this.isActive,
// //     required this.createdDate,
// //     this.updatedDate,
// //   });
// //
// //   factory TaxMapping.fromJson(Map<String, dynamic> json) {
// //     return TaxMapping(
// //       foodBeverageRestaurantTaxMappingId: json['foodBeverageRestaurantTaxMappingId'] ?? 0,
// //       foodBeverageId: json['foodBeverageId'] ?? 0,
// //       taxId: json['taxId'] ?? 0,
// //       taxName: json['taxName'] ?? '',
// //       percentage: (json['percentage'] ?? 0.0).toDouble(),
// //       isActive: json['isActive'] ?? false,
// //       createdDate: json['createdDate'] ?? '',
// //       updatedDate: json['updatedDate'],
// //     );
// //   }
// // }
// //
// // class ServiceTaxMapping {
// //   // Add fields based on your API response
// //   // This is a placeholder based on the empty array in your response
// //   ServiceTaxMapping();
// //
// //   factory ServiceTaxMapping.fromJson(Map<String, dynamic> json) {
// //     return ServiceTaxMapping();
// //   }
// // }
// //
// // class Pagination {
// //   final int total;
// //   final int page;
// //   final int limit;
// //   final int totalPages;
// //
// //   Pagination({
// //     required this.total,
// //     required this.page,
// //     required this.limit,
// //     required this.totalPages,
// //   });
// //
// //   factory Pagination.fromJson(Map<String, dynamic> json) {
// //     return Pagination(
// //       total: json['total'] ?? 0,
// //       page: json['page'] ?? 1,
// //       limit: json['limit'] ?? 10,
// //       totalPages: json['totalPages'] ?? 1,
// //     );
// //   }
// // }
// //
// // // Request Models
// // class FoodBeverageRequest {
// //   final PaginationRequest paginationRequest;
// //   final FoodFilter foodFilter;
// //
// //   FoodBeverageRequest({
// //     required this.paginationRequest,
// //     required this.foodFilter,
// //   });
// //
// //   Map<String, dynamic> toJson() {
// //     return {
// //       'paginationRequest': paginationRequest.toJson(),
// //       'foodFillter': foodFilter.toJson(),
// //     };
// //   }
// // }
// //
// // class PaginationRequest {
// //   final int page;
// //   final int limit;
// //
// //   PaginationRequest({
// //     required this.page,
// //     required this.limit,
// //   });
// //
// //   Map<String, dynamic> toJson() {
// //     return {
// //       'page': page,
// //       'limit': limit,
// //     };
// //   }
// // }
// //
// // class FoodFilter {
// //   final int? foodCategoryId;
// //   final List<int>? typeId;
// //   final bool? isVeg;
// //   final bool? status;
// //   final int? restaurantId;
// //   final String? searchTerm;
// //   final String? fromDate;
// //   final String? toDate;
// //   final String? orderBy;
// //   final String? order;
// //   final bool? getAll;
// //
// //   FoodFilter({
// //     this.foodCategoryId,
// //     this.typeId,
// //     this.isVeg,
// //     this.status,
// //     this.restaurantId,
// //     this.searchTerm,
// //     this.fromDate,
// //     this.toDate,
// //     this.orderBy,
// //     this.order,
// //     this.getAll,
// //   });
// //
// //   Map<String, dynamic> toJson() {
// //     return {
// //       'foodCategoryId': foodCategoryId,
// //       'typeId': typeId,
// //       'isVeg': isVeg,
// //       'status': status,
// //       'restaurantId': restaurantId,
// //       'searchTerm': searchTerm,
// //       'fromDate': fromDate,
// //       'toDate': toDate,
// //       'orderBy': orderBy,
// //       'order': order,
// //       'getAll': getAll,
// //     };
// //   }
// // }
// //
// // class FoodBeverageModel {
// //   final String imageAsset;
// //   final String name;
// //   final String category;
// //   final double price;
// //   final String hotelName;
// //   final String status;
// //   final double discountPercent;
// //   final int quantity;
// //   final double discountedPrice;
// //
// //   // Additional fields from API
// //   final int foodBeverageId;
// //   final bool isVeg;
// //   final String description;
// //   final double kcal;
// //   final String createdDate;
// //   final String updatedDate;
// //
// //   FoodBeverageModel({
// //     required this.imageAsset,
// //     required this.name,
// //     required this.category,
// //     required this.price,
// //     required this.hotelName,
// //     required this.status,
// //     required this.discountPercent,
// //     required this.quantity,
// //     required this.discountedPrice,
// //     required this.foodBeverageId,
// //     required this.isVeg,
// //     required this.description,
// //     required this.kcal,
// //     required this.createdDate,
// //     required this.updatedDate,
// //   });
// //
// //   void updateDiscount(double newDiscount) {
// //   }
// // }