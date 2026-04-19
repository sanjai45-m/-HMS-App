import 'package:flutter/foundation.dart';

class PackageModel {
  final int id;
  final String name;
  final String subtitle;
  final String duration;
  final String status;
  final String image;
  final String date;

  /// base price (original)
  final double price;

  /// mutable fields
  double discountPercent;
  bool selected;

  PackageModel({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.price,
    required this.duration,
    required this.status,
    required this.image,
    required this.date,
    this.discountPercent = 0.0,
    this.selected = false,
  });

  /// final price after discount
  double get discountPrice => price - (price * discountPercent / 100);

  /// create a copy (not used right now, but handy)
  PackageModel copyWith({
    double? discountPercent,
    bool? selected,
  }) {
    return PackageModel(
      id: id,
      name: name,
      subtitle: subtitle,
      price: price,
      duration: duration,
      status: status,
      image: image,
      date: date,
      discountPercent: discountPercent ?? this.discountPercent,
      selected: selected ?? this.selected,
    );
  }
}
