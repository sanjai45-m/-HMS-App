class UpdateAddOnModel {
  final int addOnId;
  final String addOnName;
  final String description;
  final bool isThisFree;
  final double price;
  final int branchId;
  final String taxJson;
  final bool status;

  UpdateAddOnModel({
    required this.addOnId,
    required this.addOnName,
    required this.description,
    required this.isThisFree,
    required this.price,
    required this.branchId,
    required this.taxJson,
    required this.status,
  });

  Map<String, dynamic> toJson() {
    return {
      'addOnId': addOnId,
      'addOnName': addOnName,
      'description': description,
      'isThisFree': isThisFree,
      'price': price,
      'branchId': branchId,
      'taxJson': taxJson,
      'status': status,
    };
  }

  factory UpdateAddOnModel.fromJson(Map<String, dynamic> json) {
    return UpdateAddOnModel(
      addOnId: json['addOnId'],
      addOnName: json['addOnName'],
      description: json['description'],
      isThisFree: json['isThisFree'],
      price: json['price']?.toDouble(),
      branchId: json['branchId'],
      taxJson: json['taxJson'],
      status: json['status'],
    );
  }
}