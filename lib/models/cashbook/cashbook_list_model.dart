
class CashbookResponse {
  final List<CashbookTransactionModel> date;
  final double openingBalance;
  final double closingBalance;
  final Pagination pagination;

  CashbookResponse({
    required this.date,
    required this.openingBalance,
    required this.closingBalance,
    required this.pagination,
  });

  factory CashbookResponse.fromJson(Map<String, dynamic> json) {
    return CashbookResponse(
      date: (json['date'] as List<dynamic>? ?? [])
          .map((e) => CashbookTransactionModel.fromJson(e))
          .toList(),
      openingBalance: (json['openingBalance'] as num?)?.toDouble() ?? 0.0,
      closingBalance: (json['closingBalance'] as num?)?.toDouble() ?? 0.0,
      pagination: Pagination.fromJson(json['pagination']),
    );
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
      total: json['total'] ?? 0,
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 10,
      totalPages: json['totalPages'] ?? 1,
    );
  }
}

class CashbookTransactionModel {
  final int cashBookTransactionId;
  final DateTime enteredDate;
  final double amount;
  final String paymentType;
  final String purpose;
  final double runningBalance;
  final DateTime createdDate;

  CashbookTransactionModel({
    required this.cashBookTransactionId,
    required this.enteredDate,
    required this.amount,
    required this.paymentType,
    required this.purpose,
    required this.runningBalance,
    required this.createdDate,
  });

  factory CashbookTransactionModel.fromJson(Map<String, dynamic> json) {
    return CashbookTransactionModel(
      cashBookTransactionId: json['cashBookTransactionId'],
      enteredDate: DateTime.parse(json['enteredDate']),
      amount: (json['amount'] as num).toDouble(),
      paymentType: json['paymentType'],
      purpose: json['purpose'],
      runningBalance: (json['runningBalance'] as num).toDouble(),
      createdDate: DateTime.parse(json['createdDate']),
    );
  }
}


class CashbookRequest {
  final CashbookFilter filter;
  final PaginationRequest pagination;

  CashbookRequest({required this.filter, required this.pagination});

  Map<String, dynamic> toJson() => {
    "filter": filter.toJson(),
    "pagination": pagination.toJson(),
  };
}

class PaginationRequest {
  final int page;
  final int limit;

  PaginationRequest({
    required this.page,
    required this.limit,
  });

  Map<String, dynamic> toJson() {
    return {
      'page': page,
      'limit': limit,
    };
  }
}

class CashbookFilter {
  final String? fromDate;
  final String? toDate;
  final String? paymentType;
  final String? searchTerm;
  final String? orderBy;
  final String? order;
  final bool? getAll;

  CashbookFilter({
    this.fromDate,
    this.toDate,
    this.paymentType,
    this.searchTerm,
    this.orderBy,
    this.order,
    this.getAll,
  });

  Map<String, dynamic> toJson() => {
    if (fromDate != null) "fromDate": fromDate,
    if (toDate != null) "toDate": toDate,
    if (paymentType != null) "paymentType": paymentType,
    if (searchTerm != null) "searchTerm": searchTerm,
    if (orderBy != null) "orderBy": orderBy,
    if (order != null) "order": order,
    if (getAll != null) "getAll": getAll,
  };
}
