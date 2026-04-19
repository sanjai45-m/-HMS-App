import 'package:hms_backoffice/models/restaurant_model/restaurant_details_model.dart';

/// ─────────────────────────────────────────────────────────────
/// TIME RANGE MODEL
/// ─────────────────────────────────────────────────────────────
class TimeRange {
  final String start; // e.g., "8:00 AM"
  final String end; // e.g., "11:00 AM"

  const TimeRange({required this.start, required this.end});

  TimeRange copyWith({String? start, String? end}) {
    return TimeRange(start: start ?? this.start, end: end ?? this.end);
  }

  Map<String, dynamic> toMap() {
    return {'start': start, 'end': end};
  }

  factory TimeRange.fromMap(Map<String, dynamic> map) {
    return TimeRange(
      start: map['start']?.toString() ?? "",
      end: map['end']?.toString() ?? "",
    );
  }
}

/// ─────────────────────────────────────────────────────────────
/// RESTAURANT MODEL
/// ─────────────────────────────────────────────────────────────
// In your restaurant_model.dart
class RestaurantModel {
  final int id;
  final String name;
  final String category;
  final bool status;
  final String service;
  final String days;
  final String? openTime;
  final String? closeTime;
  final String image;
  final String restaurantId;
  final String branchName;
  final String? mobileNumber;
  final String? email;
  final String? description;
  final bool hasRoomService;
  final bool hasBuffet;
  final String? breakfastStart;
  final String? breakfastEnd;
  final String? lunchStart;
  final String? lunchEnd;
  final String? dinnerStart;
  final String? dinnerEnd;
  final String? buffetStart;
  final String? buffetEnd;
  final String? createdOn;
  final String? updatedOn;
  final List<RestaurantType>? restaurantTypes;
  final List<Cuisine>? cuisines;
  final List<OperatingDay>? operatingDays;
  final List<String>? amenities;
  final List<dynamic>? images;

  RestaurantModel({
    required this.name,
    required this.category,
    required this.status,
    required this.service,
    required this.days,
    this.openTime,
    this.closeTime,
    required this.image,
    required this.restaurantId,
    required this.branchName,
    this.mobileNumber,
    this.email,
    this.description,
    required this.hasRoomService,
    required this.hasBuffet,
    this.breakfastStart,
    this.breakfastEnd,
    this.lunchStart,
    this.lunchEnd,
    this.dinnerStart,
    this.dinnerEnd,
    this.buffetStart,
    this.buffetEnd,
    this.restaurantTypes,
    this.cuisines,
    this.operatingDays,
    this.amenities,
    this.images,
    required this.id, this.createdOn, this.updatedOn,
  });
}
