import 'dart:ui';
import '../../core/utils/constant.dart';

class FoodCategoryModel {
  final int foodCategoryId;
  final int restaurantId;
  final String restaurantName;
  final String foodCategoryName;
  final String description;
  final String imageUrl;
  final bool status;
  final DateTime createdDate;
  final DateTime? updatedDate;

  FoodCategoryModel({
    required this.foodCategoryId,
    required this.restaurantId,
    required this.restaurantName,
    required this.foodCategoryName,
    required this.description,
    required this.imageUrl,
    required this.status,
    required this.createdDate,
    this.updatedDate,
  });

  factory FoodCategoryModel.fromJson(Map<String, dynamic> json) {
    return FoodCategoryModel(
      foodCategoryId: json['foodCategoryId'] as int,
      restaurantId: json['restaurantId'] as int,
      restaurantName: json['restaurantName'] as String,
      foodCategoryName: json['foodCategoryName'] as String,
      description: json['description'] as String,
      imageUrl: json['imageUrl'] as String,
      status: json['status'] as bool,
      createdDate: DateTime.parse(json['createdDate'] as String),
      updatedDate: json['updatedDate'] != null
          ? DateTime.parse(json['updatedDate'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'foodCategoryId': foodCategoryId,
      'restaurantId': restaurantId,
      'restaurantName': restaurantName,
      'foodCategoryName': foodCategoryName,
      'description': description,
      'imageUrl': imageUrl,
      'status': status,
      'createdDate': createdDate.toIso8601String(),
      'updatedDate': updatedDate?.toIso8601String(),
    };
  }


  String get fullImageUrl {
    if (imageUrl.startsWith('http')) {
      return imageUrl;
    }
    return '${BaseUrl.imageUrl}$imageUrl';
  }


  String get statusText => status ? 'Active' : 'Inactive';

  // Helper method to get status color
  Color get statusColor => status ? const Color(0xFF1FA155) : const Color(0xFFD32F2F);


  Color get statusBackgroundColor => status ? const Color(0xFFF4FFF1) : const Color(0xFFFFF1F1);

  // Helper method to get status border color
  Color get statusBorderColor => status ? const Color(0xFFD7F2CD) : const Color(0xFFF8C8C8);
}

