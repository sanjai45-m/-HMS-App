class StockAdjustmentRequest {
  final bool reduceStock;
  final int itemId;
  final double quantity;
  final int measurementId;
  final DateTime date;

  StockAdjustmentRequest({
    required this.reduceStock,
    required this.itemId,
    required this.quantity,
    required this.measurementId,
    required this.date,
  });

  Map<String, dynamic> toJson() {
    return {
      'redcueStock': reduceStock,
      'itemId': itemId,
      'quantity': quantity,
      'measurementId': measurementId,
      'date': date.toIso8601String(),
    };
  }
}

class StockAdjustmentResponse {
  final String message;
  final bool success;

  StockAdjustmentResponse({required this.message, required this.success});

  factory StockAdjustmentResponse.fromJson(Map<String, dynamic> json) {
    return StockAdjustmentResponse(
      message: json['message'] ?? '',
      // If the API doesn't return a 'success' field, assume true for 200/201 status
      success: json['success'] ?? true,
    );
  }
}
