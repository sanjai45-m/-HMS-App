class OtaPaymentsResponse {
  final String message;
  final List<OtaPaymentModel> otaPayments;
  final Pagination pagination;

  OtaPaymentsResponse({
    required this.message,
    required this.otaPayments,
    required this.pagination,
  });

  factory OtaPaymentsResponse.fromJson(Map<String, dynamic> json) {
    return OtaPaymentsResponse(
      message: json['message'] ?? '',
      otaPayments: (json['otaPayments'] as List<dynamic>? ?? [])
          .map((e) => OtaPaymentModel.fromJson(e))
          .toList(),
      pagination: Pagination.fromJson(
        json['pagination'] as Map<String, dynamic>? ?? {},
      ),
    );
  }
}


class OtaPaymentDocument {
  final int otaPaymentDocumentId;
  final String documentType;
  final String documentPath;
  final int fileSizeKb;

  OtaPaymentDocument({
    required this.otaPaymentDocumentId,
    required this.documentType,
    required this.documentPath,
    required this.fileSizeKb,
  });

  factory OtaPaymentDocument.fromJson(Map<String, dynamic> json) {
    return OtaPaymentDocument(
      otaPaymentDocumentId: json['otaPaymentDocumentId'] ?? 0,
      documentType: json['documentType'] ?? '',
      documentPath: json['documentPath'] ?? '',
      fileSizeKb: json['fileSizeKb'] ?? 0,
    );
  }
}

class OtaPaymentModel {
  final int otaPaymentId;
  final int accountId;
  final String bankName;
  final String bankAccountNo;
  final String source;
  final DateTime paymentDate;
  final double amount;
  final String paymentType;
  final String remarks;
  final bool status;
  final DateTime createdDate;
  final List<OtaPaymentDocument> documents;

  OtaPaymentModel({
    required this.otaPaymentId,
    required this.accountId,
    required this.bankName,
    required this.bankAccountNo,
    required this.source,
    required this.paymentDate,
    required this.amount,
    required this.paymentType,
    required this.remarks,
    required this.status,
    required this.createdDate,
    required this.documents,
  });

  factory OtaPaymentModel.fromJson(Map<String, dynamic> json) {
    return OtaPaymentModel(
      otaPaymentId: json['otaPaymentId'] ?? 0,
      accountId: json['accountId'] ?? 0,
      bankName: json['bankName'] ?? '',
      bankAccountNo: json['bankAccountNo'] ?? '',
      source: json['source'] ?? '',
      paymentDate: DateTime.parse(json['paymentDate']),
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      paymentType: json['paymentType'] ?? '',
      remarks: json['remarks'] ?? '',
      status: json['status'] ?? false,
      createdDate: DateTime.parse(json['createdDate']),
      documents: (json['documents'] as List<dynamic>? ?? [])
          .map((e) => OtaPaymentDocument.fromJson(e))
          .toList(),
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

class OtaPaymentsRequest {
  final OtaPaymentsFilter filter;
  final int page;
  final int limit;

  OtaPaymentsRequest({
    required this.filter,
    required this.page,
    required this.limit,
  });

  Map<String, dynamic> toJson() {
    return {
      "filter": filter.toJson(),
      "pagination": {
        "page": page,
        "limit": limit,
      },
    };
  }
}

class OtaPaymentsFilter {
  final int? accountId;
  final String? source;
  final String? paymentType;
  final bool? status;
  final String? fromDate;
  final String? toDate;
  final String? searchTerm;
  final String? orderBy;
  final String? order;
  final bool? getAll;

  OtaPaymentsFilter({
    this.accountId,
    this.source,
    this.paymentType,
    this.status,
    this.fromDate,
    this.toDate,
    this.searchTerm,
    this.orderBy,
    this.order,
    this.getAll,
  });

  Map<String, dynamic> toJson() {
    return {
      if (accountId != null) "accountId": accountId,
      if (source != null) "source": source,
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
}
