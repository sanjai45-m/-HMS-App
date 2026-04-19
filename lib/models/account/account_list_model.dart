class AccountsResponse {
  final String message;
  final List<AccountModel> accounts;
  final Pagination pagination;

  AccountsResponse({
    required this.message,
    required this.accounts,
    required this.pagination,
  });

  factory AccountsResponse.fromJson(Map<String, dynamic> json) {
    return AccountsResponse(
      message: json['message'] ?? '',
      accounts: (json['accounts'] as List<dynamic>? ?? [])
          .map((e) => AccountModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      pagination: Pagination.fromJson(
        json['pagination'] as Map<String, dynamic>? ?? {},
      ),
    );
  }
}

class AccountModel {
  final int accountId;
  final String bankName;
  final String bankAccountNo;
  final String bankNickName;
  final String bankImagePath;
  final double balance;
  final double openingBalance;
  final double closingBalance;
  final bool status;
  final DateTime createdDate;
  final DateTime? updatedDate;

  AccountModel({
    required this.accountId,
    required this.bankName,
    required this.bankAccountNo,
    required this.bankImagePath,
    required this.bankNickName,
    required this.openingBalance,
    required this.closingBalance,
    required this.balance,
    required this.status,
    required this.createdDate,
    this.updatedDate,
  });

  factory AccountModel.fromJson(Map<String, dynamic> json) {
    return AccountModel(
      accountId: json['accountId'] ?? 0,
      bankName: json['bankName'] ?? '',
      bankAccountNo: json['bankAccountNo'] ?? '',
      bankNickName: json['bankNickName'] ?? '',
      bankImagePath: json['bankImagePath'] ?? '',
      openingBalance: (json['openingBalance'] as num?)?.toDouble() ?? 0.0,
      closingBalance: (json['closingBalance'] as num?)?.toDouble() ?? 0.0,
      balance: (json['balance'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] ?? false,
      createdDate: DateTime.parse(json['createdDate']),
      updatedDate: json['updatedDate'] != null
          ? DateTime.parse(json['updatedDate'])
          : null,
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

class AccountRequest {
  final AccountFilter filter;
  final int page;
  final int limit;

  AccountRequest({
    required this.filter,
    required this.page,
    required this.limit,
  });

  Map<String, dynamic> toJson() {
    return {
      "filter": filter.toJson(),
      "pagination": {"page": page, "limit": limit}
    };
  }
}

class AccountFilter {
  final bool? status;
  final String? searchTerm;
  final String? fromDate;
  final String? toDate;
  final String? date;
  final String? orderBy;
  final String? order;
  final bool? getAll;

  AccountFilter({
    this.status,
    this.searchTerm,
    this.fromDate,
    this.toDate,
    this.date,
    this.orderBy,
    this.order,
    this.getAll,
  });

  Map<String, dynamic> toJson() => {
    if (status != null) "status": status,
    if (searchTerm != null) "searchTerm": searchTerm,
    if (fromDate != null) "fromDate": fromDate,
    if (toDate != null) "toDate": toDate,
    if (date != null) "date": date,
    if (orderBy != null) "orderBy": orderBy,
    if (order != null) "order": order,
    if (getAll != null) "getAll": getAll,
  };
}