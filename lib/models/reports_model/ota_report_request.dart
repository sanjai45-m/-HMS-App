class OtaReportRequest {
  final String? fromDate;
  final String? toDate;
  final String? otaName;

  OtaReportRequest({
    required this.fromDate,
    required this.toDate,
    this.otaName,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {'fromDate': fromDate, 'toDate': toDate};
    if (otaName != null && otaName!.isNotEmpty) {
      data['otaName'] = otaName;
    }
    return data;
  }
}

class OtaReportSummary {
  final int totalOTABookings;
  final double grossRevenue;
  final double totalCommission;
  final double netRevenue;
  final double paidAmount;
  final double pendingAmount;
  final double gstAmount;

  OtaReportSummary({
    required this.totalOTABookings,
    required this.grossRevenue,
    required this.totalCommission,
    required this.netRevenue,
    required this.paidAmount,
    required this.pendingAmount,
    required this.gstAmount,
  });

  factory OtaReportSummary.fromJson(Map<String, dynamic> json) {
    return OtaReportSummary(
      totalOTABookings: json['totalOTABookings'] as int? ?? 0,
      grossRevenue: (json['grossRevenue'] as num?)?.toDouble() ?? 0.0,
      totalCommission: (json['totalCommission'] as num?)?.toDouble() ?? 0.0,
      netRevenue: (json['netRevenue'] as num?)?.toDouble() ?? 0.0,
      paidAmount: (json['paidAmount'] as num?)?.toDouble() ?? 0.0,
      pendingAmount: (json['pendingAmount'] as num?)?.toDouble() ?? 0.0,
      gstAmount: (json['gstAmount'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class OtaReportDetail {
  final String otaName;
  final int totalBookings;
  final int roomNights;
  final double grossRevenue;
  final double commissionPercentage;
  final double commissionAmount;
  final double netRevenue;
  final double paidAmount;
  final double pendingAmount;
  final double gstAmount;

  OtaReportDetail({
    required this.otaName,
    required this.totalBookings,
    required this.roomNights,
    required this.grossRevenue,
    required this.commissionPercentage,
    required this.commissionAmount,
    required this.netRevenue,
    required this.paidAmount,
    required this.pendingAmount,
    required this.gstAmount,
  });

  factory OtaReportDetail.fromJson(Map<String, dynamic> json) {
    return OtaReportDetail(
      otaName: json['otaName'] as String? ?? '',
      totalBookings: json['totalBookings'] as int? ?? 0,
      roomNights: json['roomNights'] as int? ?? 0,
      grossRevenue: (json['grossRevenue'] as num?)?.toDouble() ?? 0.0,
      commissionPercentage:
      (json['commissionPercentage'] as num?)?.toDouble() ?? 0.0,
      commissionAmount: (json['commissionAmount'] as num?)?.toDouble() ?? 0.0,
      netRevenue: (json['netRevenue'] as num?)?.toDouble() ?? 0.0,
      paidAmount: (json['paidAmount'] as num?)?.toDouble() ?? 0.0,
      pendingAmount: (json['pendingAmount'] as num?)?.toDouble() ?? 0.0,
      gstAmount: (json['gstAmount'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class OtaReportResponse {
  final OtaReportSummary summary;
  final List<OtaReportDetail> details;

  OtaReportResponse({required this.summary, required this.details});

  factory OtaReportResponse.fromJson(Map<String, dynamic> json) {
    final summary = OtaReportSummary.fromJson(
      json['summary'] as Map<String, dynamic>,
    );
    final detailsRaw = json['details'] as List<dynamic>? ?? [];
    final details = detailsRaw
        .map((e) => OtaReportDetail.fromJson(e as Map<String, dynamic>))
        .toList();

    return OtaReportResponse(summary: summary, details: details);
  }
}
