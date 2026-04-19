class FoodItemResponse {
  Data? data;

  FoodItemResponse({this.data});

  factory FoodItemResponse.fromJson(Map<String, dynamic> json) {
    return FoodItemResponse(
      data: json['data'] != null ? Data.fromJson(json['data']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  List<FoodItem>? foodItem;

  Data({this.foodItem});

  factory Data.fromJson(Map<String, dynamic> json) {
    return Data(
      foodItem: json['foodItem'] != null
          ? (json['foodItem'] as List).map((i) => FoodItem.fromJson(i)).toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (foodItem != null) {
      data['foodItem'] = foodItem!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class FoodItem {
  int? foodBeverageId;
  String? foodName;
  double? price;
  int? quantity;
  double? discountPercentage;
  double? discountedPrice;
  double? priceAfterTax;
  double? servicePrice;
  double? kcal;
  bool? isVeg;
  String? imageUrl;
  String? description;
  bool? isActive;
  String? createdDate;
  String? updatedDate;
  Restaurant? restaurant;
  Category? category;
  List<FoodType>? foodTypes;
  List<TaxMapping>? taxMappings;
  List<dynamic>? serviceTaxMappings;

  FoodItem({
    this.foodBeverageId,
    this.foodName,
    this.price,
    this.quantity,
    this.discountPercentage,
    this.discountedPrice,
    this.priceAfterTax,
    this.servicePrice,
    this.kcal,
    this.isVeg,
    this.imageUrl,
    this.description,
    this.isActive,
    this.createdDate,
    this.updatedDate,
    this.restaurant,
    this.category,
    this.foodTypes,
    this.taxMappings,
    this.serviceTaxMappings,
  });

  factory FoodItem.fromJson(Map<String, dynamic> json) {
    return FoodItem(
      foodBeverageId: json['foodBeverageId'],
      foodName: json['foodName'],
      price: json['price']?.toDouble(),
      quantity: json['quantity'],
      discountPercentage: json['discountPercentage']?.toDouble(),
      discountedPrice: json['discountedPrice']?.toDouble(),
      priceAfterTax: json['priceAfterTax']?.toDouble(),
      servicePrice: json['servicePrice']?.toDouble(),
      kcal: json['kcal'],
      isVeg: json['isVeg'],
      imageUrl: json['imageUrl'],
      description: json['description'],
      isActive: json['isActive'],
      createdDate: json['createdDate'],
      updatedDate: json['updatedDate'],
      restaurant: json['restaurant'] != null
          ? Restaurant.fromJson(json['restaurant'])
          : null,
      category: json['category'] != null
          ? Category.fromJson(json['category'])
          : null,
      foodTypes: json['foodTypes'] != null
          ? (json['foodTypes'] as List)
                .map((i) => FoodType.fromJson(i))
                .toList()
          : null,
      taxMappings: json['taxMappings'] != null
          ? (json['taxMappings'] as List)
                .map((i) => TaxMapping.fromJson(i))
                .toList()
          : null,
      serviceTaxMappings: json['serviceTaxMappings'] != null
          ? List<dynamic>.from(json['serviceTaxMappings'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['foodBeverageId'] = foodBeverageId;
    data['foodName'] = foodName;
    data['price'] = price;
    data['quantity'] = quantity;
    data['discountPercentage'] = discountPercentage;
    data['discountedPrice'] = discountedPrice;
    data['priceAfterTax'] = priceAfterTax;
    data['servicePrice'] = servicePrice;
    data['kcal'] = kcal;
    data['isVeg'] = isVeg;
    data['imageUrl'] = imageUrl;
    data['description'] = description;
    data['isActive'] = isActive;
    data['createdDate'] = createdDate;
    data['updatedDate'] = updatedDate;
    if (restaurant != null) {
      data['restaurant'] = restaurant!.toJson();
    }
    if (category != null) {
      data['category'] = category!.toJson();
    }
    if (foodTypes != null) {
      data['foodTypes'] = foodTypes!.map((v) => v.toJson()).toList();
    }
    if (taxMappings != null) {
      data['taxMappings'] = taxMappings!.map((v) => v.toJson()).toList();
    }
    if (serviceTaxMappings != null) {
      data['serviceTaxMappings'] = serviceTaxMappings;
    }
    return data;
  }
}

class Restaurant {
  int? restaurantId;
  String? restaurantName;
  String? mobileNumber;
  String? email;
  String? description;
  int? branchId;
  String? branchName;
  bool? hasRoomService;
  String? openingTime;
  String? closingTime;
  String? breakfastStart;
  String? breakfastEnd;
  String? lunchStart;
  String? lunchEnd;
  String? dinnerStart;
  String? dinnerEnd;
  bool? hasBuffet;
  String? buffetStart;
  String? buffetEnd;
  bool? status;

  Restaurant({
    this.restaurantId,
    this.restaurantName,
    this.mobileNumber,
    this.email,
    this.description,
    this.branchId,
    this.branchName,
    this.hasRoomService,
    this.openingTime,
    this.closingTime,
    this.breakfastStart,
    this.breakfastEnd,
    this.lunchStart,
    this.lunchEnd,
    this.dinnerStart,
    this.dinnerEnd,
    this.hasBuffet,
    this.buffetStart,
    this.buffetEnd,
    this.status,
  });

  factory Restaurant.fromJson(Map<String, dynamic> json) {
    return Restaurant(
      restaurantId: json['restaurantId'],
      restaurantName: json['restaurantName'],
      mobileNumber: json['mobileNumber'],
      email: json['email'],
      description: json['description'],
      branchId: json['branchId'],
      branchName: json['branchName'],
      hasRoomService: json['hasRoomService'],
      openingTime: json['openingTime'],
      closingTime: json['closingTime'],
      breakfastStart: json['breakfastStart'],
      breakfastEnd: json['breakfastEnd'],
      lunchStart: json['lunchStart'],
      lunchEnd: json['lunchEnd'],
      dinnerStart: json['dinnerStart'],
      dinnerEnd: json['dinnerEnd'],
      hasBuffet: json['hasBuffet'],
      buffetStart: json['buffetStart'],
      buffetEnd: json['buffetEnd'],
      status: json['status'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['restaurantId'] = restaurantId;
    data['restaurantName'] = restaurantName;
    data['mobileNumber'] = mobileNumber;
    data['email'] = email;
    data['description'] = description;
    data['branchId'] = branchId;
    data['branchName'] = branchName;
    data['hasRoomService'] = hasRoomService;
    data['openingTime'] = openingTime;
    data['closingTime'] = closingTime;
    data['breakfastStart'] = breakfastStart;
    data['breakfastEnd'] = breakfastEnd;
    data['lunchStart'] = lunchStart;
    data['lunchEnd'] = lunchEnd;
    data['dinnerStart'] = dinnerStart;
    data['dinnerEnd'] = dinnerEnd;
    data['hasBuffet'] = hasBuffet;
    data['buffetStart'] = buffetStart;
    data['buffetEnd'] = buffetEnd;
    data['status'] = status;
    return data;
  }
}

class Category {
  int? foodCategoryId;
  String? foodCategoryName;
  String? description;
  String? imageUrl;
  bool? status;

  Category({
    this.foodCategoryId,
    this.foodCategoryName,
    this.description,
    this.imageUrl,
    this.status,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      foodCategoryId: json['foodCategoryId'],
      foodCategoryName: json['foodCategoryName'],
      description: json['description'],
      imageUrl: json['imageUrl'],
      status: json['status'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['foodCategoryId'] = foodCategoryId;
    data['foodCategoryName'] = foodCategoryName;
    data['description'] = description;
    data['imageUrl'] = imageUrl;
    data['status'] = status;
    return data;
  }
}

class FoodType {
  int? foodBeverageTypeMappingId;
  int? foodTypeId;
  String? foodTypeName;
  String? description;

  FoodType({
    this.foodBeverageTypeMappingId,
    this.foodTypeId,
    this.foodTypeName,
    this.description,
  });

  factory FoodType.fromJson(Map<String, dynamic> json) {
    return FoodType(
      foodBeverageTypeMappingId: json['foodBeverageTypeMappingId'],
      foodTypeId: json['foodTypeId'],
      foodTypeName: json['foodTypeName'],
      description: json['description'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['foodBeverageTypeMappingId'] = foodBeverageTypeMappingId;
    data['foodTypeId'] = foodTypeId;
    data['foodTypeName'] = foodTypeName;
    data['description'] = description;
    return data;
  }
}

class TaxMapping {
  int? foodBeverageRestaurantTaxMappingId;
  int? foodBeverageId;
  int? taxId;
  String? taxName;
  double? percentage;
  bool? isActive;
  String? createdDate;
  String? updatedDate;

  TaxMapping({
    this.foodBeverageRestaurantTaxMappingId,
    this.foodBeverageId,
    this.taxId,
    this.taxName,
    this.percentage,
    this.isActive,
    this.createdDate,
    this.updatedDate,
  });

  factory TaxMapping.fromJson(Map<String, dynamic> json) {
    return TaxMapping(
      foodBeverageRestaurantTaxMappingId:
          json['foodBeverageRestaurantTaxMappingId'],
      foodBeverageId: json['foodBeverageId'],
      taxId: json['taxId'],
      taxName: json['taxName'],
      percentage: json['percentage']?.toDouble(),
      isActive: json['isActive'],
      createdDate: json['createdDate'],
      updatedDate: json['updatedDate'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['foodBeverageRestaurantTaxMappingId'] =
        foodBeverageRestaurantTaxMappingId;
    data['foodBeverageId'] = foodBeverageId;
    data['taxId'] = taxId;
    data['taxName'] = taxName;
    data['percentage'] = percentage;
    data['isActive'] = isActive;
    data['createdDate'] = createdDate;
    data['updatedDate'] = updatedDate;
    return data;
  }
}
