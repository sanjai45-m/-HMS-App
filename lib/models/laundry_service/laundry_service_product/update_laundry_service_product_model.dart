class UpdateLaundryProductModel {
  final int laundryProductId;
  final String productName;
  final String description;
  final double laundryPrice;
  final bool status;

  UpdateLaundryProductModel({
    required this.laundryProductId,
    required this.productName,
    required this.description,
    required this.laundryPrice,
    required this.status,
  });

  Map<String, dynamic> toJson() {
    return {
      "laundryProductId": laundryProductId,
      "productName": productName,
      "description": description,
      "laundryPrice": laundryPrice,
      "status": status,
    };
  }
}
