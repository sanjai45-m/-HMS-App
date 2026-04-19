import '../account/account_list_model.dart';

class AccountPaymentTrackResponse {
  final String message;
  final List<AccountPaymentTrackModel> payments;
  final List<AccountSummaryModel> accountSummary;
  final Pagination pagination;

  AccountPaymentTrackResponse({
    required this.message,
    required this.payments,
    required this.accountSummary,
    required this.pagination,
  });

  factory AccountPaymentTrackResponse.fromJson(Map<String, dynamic> json) {
    return AccountPaymentTrackResponse(
      message: json['message'] ?? '',
      payments: (json['payments'] as List<dynamic>? ?? [])
          .map(
            (e) => AccountPaymentTrackModel.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
      accountSummary: (json['accountSummary'] as List<dynamic>? ?? [])
          .map((e) => AccountSummaryModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      pagination: Pagination.fromJson(
        json['pagination'] as Map<String, dynamic>? ?? {},
      ),
    );
  }
}

class AccountPaymentTrackModel {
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

  AccountPaymentTrackModel({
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

  factory AccountPaymentTrackModel.fromJson(Map<String, dynamic> json) {
    return AccountPaymentTrackModel(
      accountPaymentTrackId: json['accountPaymentTrackId'] ?? 0,
      accountId: json['accountId'] ?? 0,
      bankName: json['bankName'] ?? '',
      bankImagePath: json['bankImagePath'] ?? '',
      bankAccountNo: json['bankAccountNo'] ?? '',
      paymentDate: DateTime.parse(json['paymentDate']),
      paymentType: json['paymentType'] ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      from: json['from'] ?? '',
      to: json['to'] ?? '',
      paymentPurpose: json['paymentPurpose'] ?? '',
      status: json['status'] ?? false,
      createdDate: DateTime.parse(json['createdDate']),
      updatedDate: json['updatedDate'] != null
          ? DateTime.parse(json['updatedDate'])
          : null,
    );
  }
}

class AccountSummaryModel {
  final int accountId;
  final String bankName;
  final String bankAccountNo;
  final double totalCredit;
  final double totalDebit;

  AccountSummaryModel({
    required this.accountId,
    required this.bankName,
    required this.bankAccountNo,
    required this.totalCredit,
    required this.totalDebit,
  });

  factory AccountSummaryModel.fromJson(Map<String, dynamic> json) {
    return AccountSummaryModel(
      accountId: json['accountId'] ?? 0,
      bankName: json['bankName'] ?? '',
      bankAccountNo: json['bankAccountNo'] ?? '',
      totalCredit: (json['totalCredit'] as num?)?.toDouble() ?? 0.0,
      totalDebit: (json['totalDebit'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class AccountPaymentTrackRequest {
  final AccountPaymentTrackFilter filter;
  final PaginationRequest pagination;

  AccountPaymentTrackRequest({required this.filter, required this.pagination});

  Map<String, dynamic> toJson() {
    return {"filter": filter.toJson(), "pagination": pagination.toJson()};
  }
}

class AccountPaymentTrackFilter {
  final int? accountId;
  final String? paymentType;
  final bool? status;
  final String? fromDate;
  final String? toDate;
  final String? searchTerm;
  final String? orderBy;
  final String? order;
  final bool? getAll;

  AccountPaymentTrackFilter({
    this.accountId,
    this.paymentType,
    this.status,
    this.fromDate,
    this.toDate,
    this.searchTerm,
    this.orderBy,
    this.order,
    this.getAll,
  });

  Map<String, dynamic> toJson() => {
    if (accountId != null) "accountId": accountId,
    if (paymentType != null) "paymentType": paymentType,
    if (status != null) "status": status,
    if (fromDate != null) "fromDate": fromDate,
    if (toDate != null) "toDate": toDate,
    if (searchTerm != null) "searchTerm": searchTerm,
    if (orderBy != null) "orderBy": orderBy,
    if (order != null) "order": order,
    if (getAll != null) "getAll": getAll,
  };
}

class PaginationRequest {
  final int page;
  final int limit;

  PaginationRequest({required this.page, required this.limit});

  Map<String, dynamic> toJson() => {"page": page, "limit": limit};
}
