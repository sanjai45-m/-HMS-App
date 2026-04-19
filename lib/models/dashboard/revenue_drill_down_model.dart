class RevenueSourceSummary {
  final double totalGrossRevenue;
  final double totalNetRevenue;
  final List<SourceWiseDetail> sourceWiseDetails;

  RevenueSourceSummary({
    required this.totalGrossRevenue,
    required this.totalNetRevenue,
    required this.sourceWiseDetails,
  });

  factory RevenueSourceSummary.fromJson(Map<String, dynamic> json) {
    return RevenueSourceSummary(
      totalGrossRevenue: (json['totalGrossRevenue'] ?? 0).toDouble(),
      totalNetRevenue: (json['totalNetRevenue'] ?? 0).toDouble(),
      sourceWiseDetails: (json['sourceWiseDetails'] as List? ?? [])
          .map((e) => SourceWiseDetail.fromJson(e))
          .toList(),
    );
  }
}

class SourceWiseDetail {
  final String source;
  final int totalRooms;
  final List<String> roomNos;
  final double grossRevenue;
  final double commission;
  final double netRevenue;

  SourceWiseDetail({
    required this.source,
    required this.totalRooms,
    required this.roomNos,
    required this.grossRevenue,
    required this.commission,
    required this.netRevenue,
  });

  factory SourceWiseDetail.fromJson(Map<String, dynamic> json) {
    return SourceWiseDetail(
      source: json['source'] ?? '',
      totalRooms: json['totalRooms'] ?? 0,
      roomNos: (json['roomNos'] as List? ?? [])
          .where((e) => e != null)
          .map((e) => e.toString())
          .toList(),
      grossRevenue: (json['grossRevenue'] ?? 0).toDouble(),
      commission: (json['commission'] ?? 0).toDouble(),
      netRevenue: (json['netRevenue'] ?? 0).toDouble(),
    );
  }
}
