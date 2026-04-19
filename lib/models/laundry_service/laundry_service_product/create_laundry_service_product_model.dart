class CreateLaundryProductModel {
  final String productName;
  final String description;
  final double laundryPrice;

  CreateLaundryProductModel({
    required this.productName,
    required this.description,
    required this.laundryPrice,
  });

  Map<String, dynamic> toJson() {
    return {
      "productName": productName,
      "description": description,
      "laundryPrice": laundryPrice,
    };
  }
}
