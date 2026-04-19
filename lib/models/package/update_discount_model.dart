// payroll/package/update_discount_model.dart
class UpdateDiscountRequest {
  final List<PackageDiscount> packageDiscounts;

  UpdateDiscountRequest({required this.packageDiscounts});

  Map<String, dynamic> toJson() {
    return {
      'packageDiscounts': packageDiscounts
          .map((discount) => discount.toJson())
          .toList(),
    };
  }

  // Alternative format if the API expects a simple array
  List<Map<String, dynamic>> toJsonArray() {
    return packageDiscounts.map((discount) => discount.toJson()).toList();
  }
}

class PackageDiscount {
  final int packageId;
  final double discountPercentage;

  PackageDiscount({required this.packageId, required this.discountPercentage});

  Map<String, dynamic> toJson() {
    return {'packageId': packageId, 'discountPercentage': discountPercentage};
  }
}

class UpdateDiscountResponse {
  final String message;

  UpdateDiscountResponse({required this.message});

  factory UpdateDiscountResponse.fromJson(Map<String, dynamic> json) {
    return UpdateDiscountResponse(message: json['message'] ?? '');
  }
}
