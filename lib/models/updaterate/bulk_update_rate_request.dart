// bulk_update_rate_request.dart
class BulkUpdateRateRequest {
  final List<int> roomTypeIds;
  final bool isPercentage;
  final bool isIncrease;
  final double value;
  final double discount;
  final String remarks;
  final DateTime startDate;
  final DateTime endDate;

  BulkUpdateRateRequest({
    required this.roomTypeIds,
    required this.isPercentage,
    required this.isIncrease,
    required this.value,
    required this.discount,
    required this.remarks,
    required this.startDate,
    required this.endDate,
  });

  Map<String, dynamic> toJson() => {
    "roomTypeIds": roomTypeIds,
    "isPercentage": isPercentage,
    "isIncrease": isIncrease,
    "value": value,
    "discount": discount,
    "remarks": remarks,
    "startDate": startDate.toIso8601String(),
    "endDate": endDate.toIso8601String(),
  };
}
