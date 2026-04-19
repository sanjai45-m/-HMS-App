import 'package:hms_backoffice/models/food/food_item_model.dart';

class FoodBeverageModel {
  String imageAsset;
  String name;
  String category;
  double price;
  List<FoodType>? foodtype;
  double discountedPrice;
  String hotelName;
  String status;
  String calories;
  double discountPercent;
  double priceAfterTax;
  int quantity;
  bool isVeg;
  bool selected;
  String description;
  String lastupdt;
  String createddt;
  int foodbeverageid;
  List<ResponseTaxMapping>? taxmapping;

  FoodBeverageModel({
    required this.imageAsset,
    required this.name,
    required this.category,
    required this.price,
    required this.hotelName,
    required this.status,
    this.discountPercent = 0,
    this.quantity = 0,
    this.isVeg = false,
    this.selected = false,
    required this.description,
    required this.createddt,
    required this.lastupdt,
    this.foodtype,
    required this.foodbeverageid,
    this.taxmapping,
    required this.calories,
    required this.priceAfterTax
  }) : discountedPrice = price;

  void updateDiscount(double percent) {
    discountPercent = percent;
    discountedPrice = price - (price * (percent / 100));
    if (discountedPrice < 0) discountedPrice = 0;
  }

  void updateQty(int qty) {
    quantity = qty;
  }

  void reset() {
    discountPercent = 0;
    discountedPrice = price;
    quantity = 0;
    selected = false;
  }
}

class ResponseTaxMapping {
  final int foodBeverageRestaurantTaxMappingId;
  final int foodBeverageId;
  final int taxId;
  final String taxName;
  final double percentage;
  final bool isActive;
  final String createdDate;
  final DateTime? updatedDate;

  ResponseTaxMapping({
    required this.foodBeverageRestaurantTaxMappingId,
    required this.foodBeverageId,
    required this.taxId,
    required this.taxName,
    required this.percentage,
    required this.isActive,
    required this.createdDate,
    this.updatedDate,
  });

  factory ResponseTaxMapping.fromJson(Map<String, dynamic> json) {
    return ResponseTaxMapping(
      foodBeverageRestaurantTaxMappingId:
          json['foodBeverageRestaurantTaxMappingId'] as int,
      foodBeverageId: json['foodBeverageId'] as int,
      taxId: json['taxId'] as int,
      taxName: json['taxName'] as String,
      percentage: (json['percentage'] as num).toDouble(),
      isActive: json['isActive'] as bool,
      createdDate: json['createdDate'] as String,
      updatedDate: json['updatedDate'] != null
          ? DateTime.parse(json['updatedDate'] as String)
          : null,
    );
  }
}

class Restaurant_Response {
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

  Restaurant_Response({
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

  factory Restaurant_Response.fromJson(Map<String, dynamic> json) {
    return Restaurant_Response(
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
