class PendingOtaSettlementData {
  final List<PendingOtaSettlementItem> settlements;
  final PendingOtaPagination pagination;

  PendingOtaSettlementData({
    required this.settlements,
    required this.pagination,
  });

  factory PendingOtaSettlementData.fromJson(Map<String, dynamic> json) {
    return PendingOtaSettlementData(
      settlements: (json['pendingOTASettlement'] as List)
          .map((e) => PendingOtaSettlementItem.fromJson(e))
          .toList(),
      pagination: PendingOtaPagination.fromJson(json['response']),
    );
  }
}


class PendingOtaSettlementItem {
  final String guestName;
  final double pendingAmount;
  final DateTime checkInDate;
  final DateTime checkOutDate;
  final String bookingCode;
  final int bookingId;
  final String source;
  final String paymentType;

  PendingOtaSettlementItem({
    required this.guestName,
    required this.pendingAmount,
    required this.checkInDate,
    required this.checkOutDate,
    required this.bookingCode,
    required this.bookingId,
    required this.source,
    required this.paymentType,
  });

  factory PendingOtaSettlementItem.fromJson(Map<String, dynamic> json) {
    return PendingOtaSettlementItem(
      guestName: json['guestName'],
      pendingAmount: (json['pendingAmount'] as num).toDouble(),
      checkInDate: DateTime.parse(json['checkInDate']),
      checkOutDate: DateTime.parse(json['checkOutDate']),
      bookingCode: json['bookingCode'],
      bookingId: json['bookingId'],
      source: json['source'],
      paymentType: json['paymentType'],
    );
  }
}

class PendingOtaPagination {
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  PendingOtaPagination({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory PendingOtaPagination.fromJson(Map<String, dynamic> json) {
    return PendingOtaPagination(
      total: json['total'],
      page: json['page'],
      limit: json['limit'],
      totalPages: json['totalPages'],
    );
  }
}


class PendingOtaSettlementRequest {
  final int page;
  final int limit;
  final String? source;
  final String? search;
  final String? fromDate;
  final String? toDate;
  final String? orderBy;
  final String? order;

  PendingOtaSettlementRequest({
    required this.page,
    required this.limit,
    this.source,
    this.search,
    this.fromDate,
    this.toDate,
    this.orderBy,
    this.order,
  });

  Map<String, dynamic> toJson() {
    final filter = <String, dynamic>{};

    if (source != null) filter["source"] = source;
    if (search != null) filter["search"] = search;
    if (fromDate != null) filter["fromDate"] = fromDate;
    if (toDate != null) filter["toDate"] = toDate;
    if (orderBy != null) filter["orderBy"] = orderBy;
    if (order != null) filter["order"] = order;

    return {
      "pagination": {
        "page": page,
        "limit": limit,
      },
      "filter": filter,
    };
  }
}
