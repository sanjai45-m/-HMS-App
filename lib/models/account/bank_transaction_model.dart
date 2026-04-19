class BankTransactionResponse {
  final String message;
  final List<BankTransactionModel> data;
  final double openingBalance;
  final double closingBalance;
  final Pagination pagination;

  BankTransactionResponse({
    required this.message,
    required this.data,
    required this.openingBalance,
    required this.closingBalance,
    required this.pagination,
  });

  factory BankTransactionResponse.fromJson(Map<String, dynamic> json) {
    return BankTransactionResponse(
      message: json['message'] as String? ?? '',
      data: (json['data'] as List? ?? [])
          .map((item) => BankTransactionModel.fromJson(item))
          .toList(),
      openingBalance: (json['openingBalance'] as num?)?.toDouble() ?? 0.0,
      closingBalance: (json['closingBalance'] as num?)?.toDouble() ?? 0.0,
      pagination: Pagination.fromJson(json['pagination'] as Map<String, dynamic>),
    );
  }
}

class BankTransactionModel {
  final int accountId;
  final String bankName;
  final String bankAccountNo;
  final String bankImagePath;
  final DateTime paymentDate;
  final String transactionSource;
  final String reference;
  final String from;
  final String to;
  final String paymentType;
  final double amount;
  final String remarks;
  final double accountBalance;

  BankTransactionModel({
    required this.accountId,
    required this.bankName,
    required this.bankAccountNo,
    required this.bankImagePath,
    required this.paymentDate,
    required this.transactionSource,
    required this.reference,
    required this.from,
    required this.to,
    required this.paymentType,
    required this.amount,
    required this.remarks,
    required this.accountBalance,
  });

  factory BankTransactionModel.fromJson(Map<String, dynamic> json) {
    return BankTransactionModel(
      accountId: json['accountId'] as int? ?? 0,
      bankName: json['bankName'] as String? ?? '',
      bankAccountNo: json['bankAccountNo'] as String? ?? '',
      bankImagePath: json['bankImagePath'] as String? ?? '',
      paymentDate: DateTime.parse(json['paymentDate'] as String? ?? DateTime.now().toIso8601String()),
      transactionSource: json['transactionSource'] as String? ?? '',
      reference: json['reference'] as String? ?? '',
      from: json['from'] as String? ?? '',
      to: json['to'] as String? ?? '',
      paymentType: json['paymentType'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      remarks: json['remarks'] as String? ?? '',
      accountBalance:
      (json['accountBalance'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'accountId': accountId,
      'bankName': bankName,
      'bankAccountNo': bankAccountNo,
      'bankImagePath': bankImagePath,
      'paymentDate': paymentDate.toIso8601String(),
      'transactionSource': transactionSource,
      'reference': reference,
      'from': from,
      'to': to,
      'paymentType': paymentType,
      'amount': amount,
      'remarks': remarks,
      'accountBalance': accountBalance,
    };
  }
}

class BankTransactionFilter {
  final int? accountId;
  final bool? status;
  final String? paymentType;
  final String? fromDate;
  final String? toDate;
  final String? searchTerm;
  final String? orderBy;
  final String? order;
  final bool getAll;

  BankTransactionFilter({
    this.accountId,
    this.status,
    this.paymentType,
    this.fromDate,
    this.toDate,
    this.searchTerm,
    this.orderBy,
    this.order,
    required this.getAll,
  });

  Map<String, dynamic> toJson() {
    return {
      'accountId': accountId,
      'status': status,
      'paymentType': paymentType,
      'fromDate': fromDate,
      'toDate': toDate,
      'searchTerm': searchTerm,
      'orderBy': orderBy,
      'order': order,
      'getAll': getAll,
    };
  }
}

class BankTransactionRequest {
  final BankTransactionFilter filter;
  final PaginationRequest pagination;

  BankTransactionRequest({
    required this.filter,
    required this.pagination,
  });

  Map<String, dynamic> toJson() {
    return {
      'filter': filter.toJson(),
      'pagination': pagination.toJson(),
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
      total: json['total'] as int? ?? 0,
      page: json['page'] as int? ?? 0,
      limit: json['limit'] as int? ?? 0,
      totalPages: json['totalPages'] as int? ?? 0,
    );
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