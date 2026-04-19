
class UpdateOrderStatusModel {
  final List<int> orderIds;
  final int orderStatus;

  UpdateOrderStatusModel({
    required this.orderIds,
    required this.orderStatus,
  });

  Map<String, dynamic> toJson() {
    return {
      'orderIds': orderIds,
      'orderStatus': orderStatus,
    };
  }

  // If you need to create from JSON as well
  factory UpdateOrderStatusModel.fromJson(Map<String, dynamic> json) {
    return UpdateOrderStatusModel(
      orderIds: List<int>.from(json['orderIds'] ?? []),
      orderStatus: json['orderStatus'] ?? 0,
    );
  }
}