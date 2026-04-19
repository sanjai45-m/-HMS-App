import 'dart:convert';
import 'package:http/http.dart' as http;

class Restaurant {
  final int restaurantId;
  final String restaurantName;

  Restaurant({required this.restaurantId, required this.restaurantName});

  factory Restaurant.fromJson(Map<String, dynamic> json) {
    return Restaurant(
      restaurantId: json['restaurantId'] ?? 0,
      restaurantName: json['restaurantName'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'restaurantId': restaurantId, 'restaurantName': restaurantName};
  }

  // For displaying in dropdowns or lists
  @override
  String toString() => restaurantName;
}
