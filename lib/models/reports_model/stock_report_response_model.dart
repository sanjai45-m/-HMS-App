class ItemTimelineResponse {
  final List<ItemTimeline> timeLine;
  final Pagination pagination;

  ItemTimelineResponse({
    required this.timeLine,
    required this.pagination,
  });

  factory ItemTimelineResponse.fromJson(Map<String, dynamic> json) {
    return ItemTimelineResponse(
      timeLine: List<ItemTimeline>.from(
        json['timeLine'].map((x) => ItemTimeline.fromJson(x)),
      ),
      pagination: Pagination.fromJson(json['pagination']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'timeLine': timeLine.map((x) => x.toJson()).toList(),
      'pagination': pagination.toJson(),
    };
  }
}

class ItemTimeline {
  final int itemId;
  final int vendorId;
  final String vendorName;
  final String itemName;
  final int measurementId;
  final String measurementName;
  final String transcationType;
  final String purchaseNo;
  final String referenceType;
  final double quantity;
  final double unitCost;
  final DateTime date;

  ItemTimeline({
    required this.itemId,
    required this.vendorId,
    required this.vendorName,
    required this.itemName,
    required this.measurementId,
    required this.measurementName,
    required this.transcationType,
    required this.purchaseNo,
    required this.referenceType,
    required this.quantity,
    required this.unitCost,
    required this.date,
  });

  factory ItemTimeline.fromJson(Map<String, dynamic> json) {
    return ItemTimeline(
      itemId: json['itemId'],
      vendorId: json['vendorId'],
      vendorName: json['vendorName'],
      itemName: json['itemName'],
      measurementId: json['measurementId'],
      measurementName: json['measurementName'],
      transcationType: json['transcationType'],
      purchaseNo: json['purchaseNo'],
      referenceType: json['referenceType'],
      quantity: (json['quantity'] as num).toDouble(),
      unitCost: (json['unitCost'] as num).toDouble(),
      date: DateTime.parse(json['date']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'itemId': itemId,
      'vendorId': vendorId,
      'vendorName': vendorName,
      'itemName': itemName,
      'measurementId': measurementId,
      'measurementName': measurementName,
      'transcationType': transcationType,
      'purchaseNo': purchaseNo,
      'referenceType': referenceType,
      'quantity': quantity,
      'unitCost': unitCost,
      'date': date.toIso8601String(),
    };
  }
}

class Pagination {
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  Pagination({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) {
    return Pagination(
      total: json['total'],
      page: json['page'],
      limit: json['limit'],
      totalPages: json['totalPages'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total': total,
      'page': page,
      'limit': limit,
      'totalPages': totalPages,
    };
  }
}
