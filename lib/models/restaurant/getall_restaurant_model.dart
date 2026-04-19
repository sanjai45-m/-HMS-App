// class RestaurantModel {
//   final int? restaurantId;
//   final int branchId;
//   final String branchName;
//   final String? restaurantName;
//   final String mobileNumber;
//   final String email;
//   final String? description;
//   final bool hasRoomService;
//   final String openingTime;
//   final String closingTime;
//   final String? breakfastStart;
//   final String? breakfastEnd;
//   final String? lunchStart;
//   final String? lunchEnd;
//   final String? dinnerStart;
//   final String? dinnerEnd;
//   final bool hasBuffet;
//   final String? buffetStart;
//   final String? buffetEnd;
//   final bool status;
//   final List<RestaurantType> restaurantTypes;
//   final List<Cuisine> cuisines;
//   final List<OperatingDay> operatingDays;
//   final List<dynamic> amenities;
//   final List<dynamic> images;
//
//   RestaurantModel({
//     required this.restaurantId,
//     required this.branchId,
//     required this.branchName,
//     required this.restaurantName,
//     required this.mobileNumber,
//     required this.email,
//     this.description,
//     required this.hasRoomService,
//     required this.openingTime,
//     required this.closingTime,
//     this.breakfastStart,
//     this.breakfastEnd,
//     this.lunchStart,
//     this.lunchEnd,
//     this.dinnerStart,
//     this.dinnerEnd,
//     required this.hasBuffet,
//     this.buffetStart,
//     this.buffetEnd,
//     required this.status,
//     required this.restaurantTypes,
//     required this.cuisines,
//     required this.operatingDays,
//     required this.amenities,
//     required this.images,
//   });
//
//   factory RestaurantModel.fromJson(Map<String, dynamic> json) {
//     return RestaurantModel(
//       restaurantId: json['restaurantId'] ?? 0,
//       branchId: json['branchId'] ?? 0,
//       branchName: json['branchName'] ?? '',
//       restaurantName: json['restaurantName'] ?? '',
//       mobileNumber: json['mobileNumber'] ?? '',
//       email: json['email'] ?? '',
//       description: json['description'],
//       hasRoomService: json['hasRoomService'] ?? false,
//       openingTime: json['openingTime'] ?? '',
//       closingTime: json['closingTime'] ?? '',
//       breakfastStart: json['breakfastStart'],
//       breakfastEnd: json['breakfastEnd'],
//       lunchStart: json['lunchStart'],
//       lunchEnd: json['lunchEnd'],
//       dinnerStart: json['dinnerStart'],
//       dinnerEnd: json['dinnerEnd'],
//       hasBuffet: json['hasBuffet'] ?? false,
//       buffetStart: json['buffetStart'],
//       buffetEnd: json['buffetEnd'],
//       status: json['status'] ?? false,
//       restaurantTypes: (json['restaurantTypes'] as List? ?? [])
//           .map((item) => RestaurantType.fromJson(item))
//           .toList(),
//       cuisines: (json['cuisines'] as List? ?? [])
//           .map((item) => Cuisine.fromJson(item))
//           .toList(),
//       operatingDays: (json['operatingDays'] as List? ?? [])
//           .map((item) => OperatingDay.fromJson(item))
//           .toList(),
//       amenities: json['amenities'] ?? [],
//       images: json['images'] ?? [],
//     );
//   }
//
//   Map<String, dynamic> toJson() {
//     return {
//       'restaurantId': restaurantId,
//       'branchId': branchId,
//       'branchName': branchName,
//       'restaurantName': restaurantName,
//       'mobileNumber': mobileNumber,
//       'email': email,
//       'description': description,
//       'hasRoomService': hasRoomService,
//       'openingTime': openingTime,
//       'closingTime': closingTime,
//       'breakfastStart': breakfastStart,
//       'breakfastEnd': breakfastEnd,
//       'lunchStart': lunchStart,
//       'lunchEnd': lunchEnd,
//       'dinnerStart': dinnerStart,
//       'dinnerEnd': dinnerEnd,
//       'hasBuffet': hasBuffet,
//       'buffetStart': buffetStart,
//       'buffetEnd': buffetEnd,
//       'status': status,
//       'restaurantTypes': restaurantTypes.map((item) => item.toJson()).toList(),
//       'cuisines': cuisines.map((item) => item.toJson()).toList(),
//       'operatingDays': operatingDays.map((item) => item.toJson()).toList(),
//       'amenities': amenities,
//       'images': images,
//     };
//   }
// }
//
// class RestaurantType {
//   final int restaurantTypeMappingId;
//   final int restaurantTypeId;
//   final String typeName;
//   final String description;
//   final bool status;
//
//   RestaurantType({
//     required this.restaurantTypeMappingId,
//     required this.restaurantTypeId,
//     required this.typeName,
//     required this.description,
//     required this.status,
//   });
//
//   factory RestaurantType.fromJson(Map<String, dynamic> json) {
//     return RestaurantType(
//       restaurantTypeMappingId: json['restaurantTypeMappingId'] ?? 0,
//       restaurantTypeId: json['restaurantTypeId'] ?? 0,
//       typeName: json['typeName'] ?? '',
//       description: json['description'] ?? '',
//       status: json['status'] ?? false,
//     );
//   }
//
//   Map<String, dynamic> toJson() {
//     return {
//       'restaurantTypeMappingId': restaurantTypeMappingId,
//       'restaurantTypeId': restaurantTypeId,
//       'typeName': typeName,
//       'description': description,
//       'status': status,
//     };
//   }
// }
//
// class Cuisine {
//   final int restaurantCuisineMappingId;
//   final int cuisineId;
//   final String cuisineName;
//   final String? description;
//   final bool status;
//
//   Cuisine({
//     required this.restaurantCuisineMappingId,
//     required this.cuisineId,
//     required this.cuisineName,
//     this.description,
//     required this.status,
//   });
//
//   factory Cuisine.fromJson(Map<String, dynamic> json) {
//     return Cuisine(
//       restaurantCuisineMappingId: json['restaurantCuisineMappingId'] ?? 0,
//       cuisineId: json['cuisineId'] ?? 0,
//       cuisineName: json['cuisineName'] ?? '',
//       description: json['description'],
//       status: json['status'] ?? false,
//     );
//   }
//
//   Map<String, dynamic> toJson() {
//     return {
//       'restaurantCuisineMappingId': restaurantCuisineMappingId,
//       'cuisineId': cuisineId,
//       'cuisineName': cuisineName,
//       'description': description,
//       'status': status,
//     };
//   }
// }
//
// class OperatingDay {
//   final int restaurantOperatingDayId;
//   final int dayId;
//   final String dayName;
//   final String shortName;
//   final bool status;
//
//   OperatingDay({
//     required this.restaurantOperatingDayId,
//     required this.dayId,
//     required this.dayName,
//     required this.shortName,
//     required this.status,
//   });
//
//   factory OperatingDay.fromJson(Map<String, dynamic> json) {
//     return OperatingDay(
//       restaurantOperatingDayId: json['restaurantOperatingDayId'] ?? 0,
//       dayId: json['dayId'] ?? 0,
//       dayName: json['dayName'] ?? '',
//       shortName: json['shortName'] ?? '',
//       status: json['status'] ?? false,
//     );
//   }
//
//   Map<String, dynamic> toJson() {
//     return {
//       'restaurantOperatingDayId': restaurantOperatingDayId,
//       'dayId': dayId,
//       'dayName': dayName,
//       'shortName': shortName,
//       'status': status,
//     };
//   }
// }