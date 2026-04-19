class FoodItem {
  final int foodBeverageId;
  final String foodName;
  final double price;
  final int quantity;
  final double discountPercentage;
  final double discountedPrice;
  final double priceAfterTax;
  final double servicePrice;
  final double kcal;
  final bool isVeg;
  final String? imageUrl;
  final String? description;
  final bool isActive;
  final DateTime createdDate;
  final DateTime? updatedDate;
  final Restaurant restaurant;
  final Category category;
  final List<FoodType> foodTypes;
  final List<TaxMapping> taxMappings;
  final List<ServiceTaxMapping> serviceTaxMappings;

  FoodItem({
    required this.foodBeverageId,
    required this.foodName,
    required this.price,
    required this.quantity,
    required this.discountPercentage,
    required this.discountedPrice,
    required this.priceAfterTax,
    required this.servicePrice,
    required this.kcal,
    required this.isVeg,
    this.imageUrl,
    this.description,
    required this.isActive,
    required this.createdDate,
    this.updatedDate,
    required this.restaurant,
    required this.category,
    required this.foodTypes,
    required this.taxMappings,
    required this.serviceTaxMappings,
  });

  factory FoodItem.fromJson(Map<String, dynamic> json) {
    return FoodItem(
      foodBeverageId: json['foodBeverageId'] as int? ?? 0,
      foodName: json['foodName'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      quantity: json['quantity'] as int? ?? 0,
      discountPercentage:
          (json['discountPercentage'] as num?)?.toDouble() ?? 0.0,
      discountedPrice: (json['discountedPrice'] as num?)?.toDouble() ?? 0.0,
      priceAfterTax: (json['priceAfterTax'] as num?)?.toDouble() ?? 0.0,
      servicePrice: (json['servicePrice'] as num?)?.toDouble() ?? 0.0,
      kcal: (json['kcal'] as num?)?.toDouble() ?? 0.0,
      isVeg: json['isVeg'] as bool? ?? true, // Default to true if null
      imageUrl: json['imageUrl'] as String?,
      description: json['description'] as String?,
      isActive: json['isActive'] as bool? ?? false,
      createdDate: json['createdDate'] != null
          ? DateTime.parse(json['createdDate'] as String)
          : DateTime.now(),
      updatedDate: json['updatedDate'] != null
          ? DateTime.parse(json['updatedDate'] as String)
          : null,
      restaurant: Restaurant.fromJson(
        json['restaurant'] as Map<String, dynamic>? ?? {},
      ),
      category: Category.fromJson(
        json['category'] as Map<String, dynamic>? ?? {},
      ),
      foodTypes:
          (json['foodTypes'] as List<dynamic>?)
              ?.map((e) => FoodType.fromJson(e as Map<String, dynamic>? ?? {}))
              .toList() ??
          [],
      taxMappings:
          (json['taxMappings'] as List<dynamic>?)
              ?.map(
                (e) => TaxMapping.fromJson(e as Map<String, dynamic>? ?? {}),
              )
              .toList() ??
          [],
      serviceTaxMappings:
          (json['serviceTaxMappings'] as List<dynamic>?)
              ?.map(
                (e) => ServiceTaxMapping.fromJson(
                  e as Map<String, dynamic>? ?? {},
                ),
              )
              .toList() ??
          [],
    );
  }
}

class Restaurant {
  final int restaurantId;
  final String? restaurantName;
  final String? mobileNumber;
  final String? email;
  final String? description;
  final int branchId;
  final String? branchName;
  final bool hasRoomService;
  final String? openingTime;
  final String? closingTime;
  final String? breakfastStart;
  final String? breakfastEnd;
  final String? lunchStart;
  final String? lunchEnd;
  final String? dinnerStart;
  final String? dinnerEnd;
  final bool hasBuffet;
  final String? buffetStart;
  final String? buffetEnd;
  final bool status;

  Restaurant({
    required this.restaurantId,
    this.restaurantName,
    this.mobileNumber,
    this.email,
    this.description,
    required this.branchId,
    this.branchName,
    required this.hasRoomService,
    this.openingTime,
    this.closingTime,
    this.breakfastStart,
    this.breakfastEnd,
    this.lunchStart,
    this.lunchEnd,
    this.dinnerStart,
    this.dinnerEnd,
    required this.hasBuffet,
    this.buffetStart,
    this.buffetEnd,
    required this.status,
  });

  factory Restaurant.fromJson(Map<String, dynamic> json) {
    return Restaurant(
      restaurantId: json['restaurantId'] ?? 0,
      restaurantName: json['restaurantName']?.toString(),
      mobileNumber: json['mobileNumber']?.toString(),
      email: json['email']?.toString(),
      description: json['description']?.toString(),
      branchId: json['branchId'] ?? 0,
      branchName: json['branchName']?.toString(),
      hasRoomService: json['hasRoomService'] ?? false,
      openingTime: json['openingTime']?.toString(),
      closingTime: json['closingTime']?.toString(),
      breakfastStart: json['breakfastStart']?.toString(),
      breakfastEnd: json['breakfastEnd']?.toString(),
      lunchStart: json['lunchStart']?.toString(),
      lunchEnd: json['lunchEnd']?.toString(),
      dinnerStart: json['dinnerStart']?.toString(),
      dinnerEnd: json['dinnerEnd']?.toString(),
      hasBuffet: json['hasBuffet'] ?? false,
      buffetStart: json['buffetStart']?.toString(),
      buffetEnd: json['buffetEnd']?.toString(),
      status: json['status'] ?? false,
    );
  }
}

class Category {
  final int foodCategoryId;
  final String foodCategoryName;
  final String? description;
  final String? imageUrl;
  final bool status;

  Category({
    required this.foodCategoryId,
    required this.foodCategoryName,
    required this.description,
    required this.imageUrl,
    required this.status,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      foodCategoryId: json['foodCategoryId'] as int,
      foodCategoryName: json['foodCategoryName'] as String,
      description: json['description'] as String?,
      imageUrl: json['imageUrl'] as String?,
      status: json['status'] as bool,
    );
  }
}

class FoodType {
  final int foodBeverageTypeMappingId;
  final int foodTypeId;
  final String foodTypeName;
  final String? description;

  FoodType({
    required this.foodBeverageTypeMappingId,
    required this.foodTypeId,
    required this.foodTypeName,
    required this.description,
  });

  factory FoodType.fromJson(Map<String, dynamic> json) {
    return FoodType(
      foodBeverageTypeMappingId: json['foodBeverageTypeMappingId'] as int,
      foodTypeId: json['foodTypeId'] as int,
      foodTypeName: json['foodTypeName'] as String,
      description: json['description'] as String?,
    );
  }
}

class TaxMapping {
  final int foodBeverageRestaurantTaxMappingId;
  final int foodBeverageId;
  final int taxId;
  final String taxName;
  final double percentage;
  final bool isActive;
  final DateTime createdDate;
  final DateTime? updatedDate;

  TaxMapping({
    required this.foodBeverageRestaurantTaxMappingId,
    required this.foodBeverageId,
    required this.taxId,
    required this.taxName,
    required this.percentage,
    required this.isActive,
    required this.createdDate,
    this.updatedDate,
  });

  factory TaxMapping.fromJson(Map<String, dynamic> json) {
    return TaxMapping(
      foodBeverageRestaurantTaxMappingId:
          json['foodBeverageRestaurantTaxMappingId'] as int,
      foodBeverageId: json['foodBeverageId'] as int,
      taxId: json['taxId'] as int,
      taxName: json['taxName'] as String,
      percentage: (json['percentage'] as num).toDouble(),
      isActive: json['isActive'] as bool,
      createdDate: DateTime.parse(json['createdDate'] as String),
      updatedDate: json['updatedDate'] != null
          ? DateTime.parse(json['updatedDate'] as String)
          : null,
    );
  }
}

class ServiceTaxMapping {
  final int foodBeverageRestaurantTaxMappingId;
  final int foodBeverageId;
  final int taxId;
  final String taxName;
  final double percentage;
  final bool isActive;
  final DateTime createdDate;
  final DateTime? updatedDate;

  ServiceTaxMapping({
    required this.foodBeverageRestaurantTaxMappingId,
    required this.foodBeverageId,
    required this.taxId,
    required this.taxName,
    required this.percentage,
    required this.isActive,
    required this.createdDate,
    this.updatedDate,
  });

  factory ServiceTaxMapping.fromJson(Map<String, dynamic> json) {
    return ServiceTaxMapping(
      foodBeverageRestaurantTaxMappingId:
          json['foodBeverageRestaurantTaxMappingId'] as int,
      foodBeverageId: json['foodBeverageId'] as int,
      taxId: json['taxId'] as int,
      taxName: json['taxName'] as String,
      percentage: (json['percentage'] as num).toDouble(),
      isActive: json['isActive'] as bool,
      createdDate: DateTime.parse(json['createdDate'] as String),
      updatedDate: json['updatedDate'] != null
          ? DateTime.parse(json['updatedDate'] as String)
          : null,
    );
  }
}
