class CreateRestaurantModel {
  final String breakfastEnd;
  final String buffetStart;
  final String operatingDaysJson;
  final bool hasRoomService;
  final List<int> restaurantTypeIds;
  final String closingTime;
  final String openingTime;
  final String breakfastStart;
  final String restaurantName;
  final String dinnerEnd;
  final String mobileNumber;
  final String dinnerStart;
  final String lunchEnd;
  final bool status;
  final List<int> cuisineIds;
  final List<String> images;
  final String lunchStart;
  final String buffetEnd;
  final bool hasBuffet;
  final String email;
  final String description;
  final int branchId;

  CreateRestaurantModel({
    required this.breakfastEnd,
    required this.buffetStart,
    required this.operatingDaysJson,
    required this.hasRoomService,
    required this.restaurantTypeIds,
    required this.closingTime,
    required this.openingTime,
    required this.breakfastStart,
    required this.restaurantName,
    required this.dinnerEnd,
    required this.mobileNumber,
    required this.dinnerStart,
    required this.lunchEnd,
    required this.status,
    required this.cuisineIds,
    required this.images,
    required this.lunchStart,
    required this.buffetEnd,
    required this.hasBuffet,
    required this.email,
    required this.description,
    required this.branchId,
  });

  Map<String, dynamic> toJson() {
    return {
      'BreakfastEnd': breakfastEnd,
      'BuffetStart': buffetStart,
      'OperatingDaysJson': operatingDaysJson,
      'HasRoomService': hasRoomService,
      'RestaurantTypeIds': restaurantTypeIds,
      'ClosingTime': closingTime,
      'OpeningTime': openingTime,
      'BreakfastStart': breakfastStart,
      'RestaurantName': restaurantName,
      'DinnerEnd': dinnerEnd,
      'MobileNumber': mobileNumber,
      'DinnerStart': dinnerStart,
      'LunchEnd': lunchEnd,
      'Status': status,
      'CuisineIds': cuisineIds,
      'Images': images,
      'LunchStart': lunchStart,
      'BuffetEnd': buffetEnd,
      'HasBuffet': hasBuffet,
      'Email': email,
      'Description': description,
      'BranchId': branchId,
    };
  }

  factory CreateRestaurantModel.fromJson(Map<String, dynamic> json) {
    return CreateRestaurantModel(
      breakfastEnd: json['BreakfastEnd'] ?? '',
      buffetStart: json['BuffetStart'] ?? '',
      operatingDaysJson: json['OperatingDaysJson'] ?? '',
      hasRoomService: json['HasRoomService'] ?? false,
      restaurantTypeIds: List<int>.from(json['RestaurantTypeIds'] ?? []),
      closingTime: json['ClosingTime'] ?? '',
      openingTime: json['OpeningTime'] ?? '',
      breakfastStart: json['BreakfastStart'] ?? '',
      restaurantName: json['RestaurantName'] ?? '',
      dinnerEnd: json['DinnerEnd'] ?? '',
      mobileNumber: json['MobileNumber'] ?? '',
      dinnerStart: json['DinnerStart'] ?? '',
      lunchEnd: json['LunchEnd'] ?? '',
      status: json['Status'] ?? false,
      cuisineIds: List<int>.from(json['CuisineIds'] ?? []),
      images: List<String>.from(json['Images'] ?? []),
      lunchStart: json['LunchStart'] ?? '',
      buffetEnd: json['BuffetEnd'] ?? '',
      hasBuffet: json['HasBuffet'] ?? false,
      email: json['Email'] ?? '',
      description: json['Description'] ?? '',
      branchId: json['BranchId'] ?? 0,
    );
  }
}
