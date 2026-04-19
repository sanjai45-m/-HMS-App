class FoodTypeResponse {
  final String message;
  final List<FoodType> foodTypes;

  FoodTypeResponse({required this.message, required this.foodTypes});

  factory FoodTypeResponse.fromJson(Map<String, dynamic> json) {
    return FoodTypeResponse(
      message: json['message'] as String,
      foodTypes: (json['foodTypes'] as List<dynamic>)
          .map((item) => FoodType.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}

class FoodType {
  final int foodTypeId;
  final String foodTypeName;
  final String description;

  FoodType({
    required this.foodTypeId,
    required this.foodTypeName,
    required this.description,
  });

  factory FoodType.fromJson(Map<String, dynamic> json) {
    return FoodType(
      foodTypeId: json['foodTypeId'] as int,
      foodTypeName: json['foodTypeName'] as String,
      description: json['description'] as String,
    );
  }
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FoodType &&
          runtimeType == other.runtimeType &&
          foodTypeId == other.foodTypeId;

  @override
  int get hashCode => foodTypeId.hashCode;
  @override
  String toString() {
    return 'FoodType{id: $foodTypeId, name: $foodTypeName, description: $description}';
  }
}
