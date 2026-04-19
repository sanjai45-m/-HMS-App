class DayCashBookRequest {
  final DayCashBookFilter filter;
  final PaginationRequest pagination;

  DayCashBookRequest({
    required this.filter,
    required this.pagination,
  });

  Map<String, dynamic> toJson() {
    return {
      "filter": filter.toJson(),
      "pagination": pagination.toJson(),
    };
  }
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

class DayCashBookFilter {
  final String? source;
  final String? fromDate;
  final String? toDate;
  final int? accountId;
  final String? transactionType;
  final bool? getAll;

  DayCashBookFilter({
    this.source,
    this.fromDate,
    this.toDate,
    this.accountId,
    this.transactionType,
    this.getAll,
  });

  Map<String, dynamic> toJson() => {
    if (source != null) "source": source,
    if (fromDate != null) "fromDate": fromDate,
    if (toDate != null) "toDate": toDate,
    if (accountId != null) "accountId": accountId,
    if (transactionType != null) "transactionType": transactionType,
    if (getAll != null) "getAll": getAll,
  };
}


class DayCashBookResponse {
  final String message;
  final DayCashBookData data;

  DayCashBookResponse({
    required this.message,
    required this.data,
  });

  factory DayCashBookResponse.fromJson(Map<String, dynamic> json) {
    return DayCashBookResponse(
      message: json["message"] ?? "",
      data: DayCashBookData.fromJson(json["data"] ?? {}),
    );
  }
}


class DayCashBookData {
  final List<CashBookModel> cashBook;
  final List<DayBookModel> dayBook;
  final List<BankSummaryModel> bankSummary;
  final double cashOpeningBalance;
  final double cashClosingBalance;
  final Pagination pagination;

  DayCashBookData({
    required this.cashBook,
    required this.dayBook,
    required this.bankSummary,
    required this.cashOpeningBalance,
    required this.cashClosingBalance,
    required this.pagination,
  });

  factory DayCashBookData.fromJson(Map<String, dynamic> json) {
    return DayCashBookData(
      cashBook: (json["cashBook"] as List<dynamic>? ?? [])
          .map((e) => CashBookModel.fromJson(e))
          .toList(),
      dayBook: (json["dayBook"] as List<dynamic>? ?? [])
          .map((e) => DayBookModel.fromJson(e))
          .toList(),
      bankSummary: (json["bankSummary"] as List<dynamic>? ?? [])
          .map((e) => BankSummaryModel.fromJson(e))
          .toList(),
      cashOpeningBalance:
      (json["cashOpeningBalance"] as num?)?.toDouble() ?? 0.0,
      cashClosingBalance:
      (json["cashClosingBalance"] as num?)?.toDouble() ?? 0.0,
      pagination: Pagination.fromJson(json["pagination"] ?? {}),
    );
  }
}

class CashBookModel {
  final int cashBookTransactionId;
  final DateTime enteredDate;
  final double amount;
  final String paymentType;
  final String purpose;
  final double runningBalance;
  final DateTime createdDate;

  CashBookModel({
    required this.cashBookTransactionId,
    required this.enteredDate,
    required this.amount,
    required this.paymentType,
    required this.purpose,
    required this.runningBalance,
    required this.createdDate,
  });

  factory CashBookModel.fromJson(Map<String, dynamic> json) {
    return CashBookModel(
      cashBookTransactionId: json["cashBookTransactionId"] ?? 0,
      enteredDate: DateTime.parse(json["enteredDate"]),
      amount: (json["amount"] as num?)?.toDouble() ?? 0.0,
      paymentType: json["paymentType"] ?? "",
      purpose: json["purpose"] ?? "",
      runningBalance: (json["runningBalance"] as num?)?.toDouble() ?? 0.0,
      createdDate: DateTime.parse(json["createdDate"]),
    );
  }
}


class DayBookModel {
  final int accountPaymentTrackId;
  final int accountId;
  final String bankName;
  final String bankImagePath;
  final String bankAccountNo;
  final DateTime paymentDate;
  final String paymentType;
  final double amount;
  final String from;
  final String to;
  final String paymentPurpose;
  final bool status;
  final DateTime createdDate;
  final DateTime? updatedDate;

  DayBookModel({
    required this.accountPaymentTrackId,
    required this.accountId,
    required this.bankName,
    required this.bankImagePath,
    required this.bankAccountNo,
    required this.paymentDate,
    required this.paymentType,
    required this.amount,
    required this.from,
    required this.to,
    required this.paymentPurpose,
    required this.status,
    required this.createdDate,
    this.updatedDate,
  });

  factory DayBookModel.fromJson(Map<String, dynamic> json) {
    return DayBookModel(
      accountPaymentTrackId: json["accountPaymentTrackId"] ?? 0,
      accountId: json["accountId"] ?? 0,
      bankName: json["bankName"] ?? "",
      bankImagePath: json["bankImagePath"] ?? "",
      bankAccountNo: json["bankAccountNo"] ?? "",
      paymentDate: DateTime.parse(json["paymentDate"]),
      paymentType: json["paymentType"] ?? "",
      amount: (json["amount"] as num?)?.toDouble() ?? 0.0,
      from: json["from"] ?? "",
      to: json["to"] ?? "",
      paymentPurpose: json["paymentPurpose"] ?? "",
      status: json["status"] ?? false,
      createdDate: DateTime.parse(json["createdDate"]),
      updatedDate: json["updatedDate"] != null
          ? DateTime.parse(json["updatedDate"])
          : null,
    );
  }
}


class BankSummaryModel {
  final int accountId;
  final String bankName;
  final String bankAccountNo;
  final double totalCredit;
  final double totalDebit;

  BankSummaryModel({
    required this.accountId,
    required this.bankName,
    required this.bankAccountNo,
    required this.totalCredit,
    required this.totalDebit,
  });

  factory BankSummaryModel.fromJson(Map<String, dynamic> json) {
    return BankSummaryModel(
      accountId: json["accountId"] ?? 0,
      bankName: json["bankName"] ?? "",
      bankAccountNo: json["bankAccountNo"] ?? "",
      totalCredit: (json["totalCredit"] as num?)?.toDouble() ?? 0.0,
      totalDebit: (json["totalDebit"] as num?)?.toDouble() ?? 0.0,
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
      total: json["total"] ?? 0,
      page: json["page"] ?? 0,
      limit: json["limit"] ?? 0,
      totalPages: json["totalPages"] ?? 0,
    );
  }
}
