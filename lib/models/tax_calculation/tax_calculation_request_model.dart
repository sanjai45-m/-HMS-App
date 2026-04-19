import 'dart:convert';

class PricingModel {
  final double price;
  final int noOfDays;
  final bool isAdditionalDiscountPercentage;
  final double additionalDiscountValue;
  final bool hasGst;

  PricingModel({
    required this.price,
    required this.noOfDays,
    required this.isAdditionalDiscountPercentage,
    required this.additionalDiscountValue,
    required this.hasGst,
  });

  PricingModel copyWith({
    double? price,
    int? noOfDays,
    bool? isAdditionalDiscountPercentage,
    double? additionalDiscountValue,
    bool? hasGst,
  }) {
    return PricingModel(
      price: price ?? this.price,
      noOfDays: noOfDays ?? this.noOfDays,
      isAdditionalDiscountPercentage: isAdditionalDiscountPercentage ?? this.isAdditionalDiscountPercentage,
      additionalDiscountValue: additionalDiscountValue ?? this.additionalDiscountValue,
      hasGst: hasGst ?? this.hasGst,
    );
  }

  factory PricingModel.fromMap(Map<String, dynamic> map) {
    return PricingModel(
      price: map['price']?.toInt() ?? 0,
      noOfDays: map['noOfDays']?.toInt() ?? 0,
      isAdditionalDiscountPercentage: map['isAdditionalDiscountPercentage'] ?? false,
      additionalDiscountValue: map['additionalDiscountValue']?.toInt() ?? 0,
      hasGst: map['hasGst'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'price': price,
      'noOfDays': noOfDays,
      'isAdditionalDiscountPercentage': isAdditionalDiscountPercentage,
      'additionalDiscountValue': additionalDiscountValue,
      'hasGst': hasGst,
    };
  }

  factory PricingModel.fromJson(String source) => PricingModel.fromMap(json.decode(source));

  String toJson() => json.encode(toMap());

  @override
  String toString() {
    return 'PricingModel(price: $price, noOfDays: $noOfDays, isAdditionalDiscountPercentage: $isAdditionalDiscountPercentage, additionalDiscountValue: $additionalDiscountValue, hasGst: $hasGst)';
  }
}