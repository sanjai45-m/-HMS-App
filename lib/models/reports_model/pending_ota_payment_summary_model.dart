class PendingOtaSourceSummaryResponse {
  final String message;
  final List<PendingOtaSourceSummary> data;

  PendingOtaSourceSummaryResponse({
    required this.message,
    required this.data,
  });

  factory PendingOtaSourceSummaryResponse.fromJson(Map<String, dynamic> json) {
    return PendingOtaSourceSummaryResponse(
      message: json['message'] ?? '',
      data: (json['data'] as List)
          .map((e) => PendingOtaSourceSummary.fromJson(e))
          .toList(),
    );
  }
}

class PendingOtaSourceSummary {
  final String source;
  final double totalPendingAmount;
  final String paymentType;

  PendingOtaSourceSummary({
    required this.source,
    required this.totalPendingAmount,
    required this.paymentType,
  });

  factory PendingOtaSourceSummary.fromJson(Map<String, dynamic> json) {
    return PendingOtaSourceSummary(
      source: json['source'] ?? '',
      totalPendingAmount: (json['totalPendingAmount'] as num).toDouble(),
      paymentType: json['paymentType'] ?? '',
    );
  }
}
