class ExpenseListResponse {
  final String message;
  final ExpenseData data;

  ExpenseListResponse({required this.message, required this.data});

  factory ExpenseListResponse.fromJson(Map<String, dynamic> json) {
    return ExpenseListResponse(
      message: json['message'] ?? '',
      data: ExpenseData.fromJson(json['data']),
    );
  }
}

class ExpenseData {
  final List<Expense> expenses;
  final double totalExpenseAmount;
  final double totalPaidAmount;
  final double totalPendingAmount;
  final PaginationInfo pagination;

  ExpenseData({
    required this.expenses,
    required this.totalExpenseAmount,
    required this.totalPaidAmount,
    required this.totalPendingAmount,
    required this.pagination,
  });

  factory ExpenseData.fromJson(Map<String, dynamic> json) {
    return ExpenseData(
      expenses: (json['expense'] as List? ?? [])
          .map((e) => Expense.fromJson(e))
          .toList(),
      totalExpenseAmount:
          (json['totalExpenseAmount'] as num?)?.toDouble() ?? 0.0,
      totalPaidAmount: (json['totalPaidAmount'] as num?)?.toDouble() ?? 0.0,
      totalPendingAmount:
          (json['totalPendingAmount'] as num?)?.toDouble() ?? 0.0,
      pagination: PaginationInfo.fromJson(json['pagination'] ?? {}),
    );
  }
}

class Expense {
  final int expenseId;
  final int? accountId;
  final int expenseCategoryId;
  final String expenseCategoryName;
  final DateTime date;
  final DateTime createdDate;
  final DateTime? dueDate;
  final String? paymentMethod;
  final double amount;
  final double totalPaid;
  final double pendingAmount;
  final String? paymentStatus;
  final String? notes;
  final List<Document> documents;
  final List<ExpensePayment> payments;

  Expense({
    required this.expenseId,
    this.accountId,
    required this.expenseCategoryId,
    required this.expenseCategoryName,
    required this.date,
    required this.createdDate,
    this.dueDate,
    this.paymentMethod,
    required this.amount,
    required this.totalPaid,
    required this.pendingAmount,
    required this.paymentStatus,
    this.notes,
    required this.documents,
    required this.payments,
  });

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      expenseId: json['expenseId'] ?? 0,
      accountId: json['accountId'],
      expenseCategoryId: json['expenseCategoryId'] ?? 0,
      expenseCategoryName: json['expenseCategoryName'] ?? '',
      date: DateTime.tryParse(json['date'] ?? '') ?? DateTime.now(),
      createdDate:
          DateTime.tryParse(json['createdDate'] ?? '') ?? DateTime.now(),
      dueDate: json['dueDate'] != null
          ? DateTime.tryParse(json['dueDate'])
          : null,
      paymentMethod: json['paymentMethod'] ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      totalPaid: (json['totalPaid'] as num?)?.toDouble() ?? 0.0,
      pendingAmount: (json['pendingAmount'] as num?)?.toDouble() ?? 0.0,
      paymentStatus: json['paymentStatus'] ?? '',
      notes: json['notes'] ?? '',
      documents: (json['documents'] as List? ?? [])
          .map((e) => Document.fromJson(e))
          .toList(),
      payments: (json['payments'] as List? ?? [])
          .map((e) => ExpensePayment.fromJson(e))
          .toList(),
    );
  }

  String get formattedDate =>
      '${date.day} ${_getMonthName(date.month)} ${date.year}';

  String _getMonthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month - 1];
  }
}

class ExpensePayment {
  final int paymentId;
  final int? accountId;
  final int expenseId;
  final String paymentType;
  final String notes;
  final double paidAmount;

  ExpensePayment({
    required this.paymentId,
    this.accountId,
    required this.expenseId,
    required this.paymentType,
    required this.notes,
    required this.paidAmount,
  });

  factory ExpensePayment.fromJson(Map<String, dynamic> json) {
    return ExpensePayment(
      paymentId: json['paymentId'] ?? 0,
      accountId: json['accountId'],
      expenseId: json['expenseId'] ?? 0,
      paymentType: json['paymentType'] ?? '',
      notes: json['notes'] ?? '',
      paidAmount: (json['paidAmount'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class Document {
  final int docId;
  final String document;

  Document({required this.docId, required this.document});

  factory Document.fromJson(Map<String, dynamic> json) {
    return Document(
      docId: json['docId'] ?? 0,
      document: json['document'] ?? '',
    );
  }
}

class PaginationInfo {
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  PaginationInfo({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory PaginationInfo.fromJson(Map<String, dynamic> json) {
    return PaginationInfo(
      total: json['total'] ?? 0,
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 30,
      totalPages: json['totalPages'] ?? 1,
    );
  }
}

class ExpenseFilterRequest {
  final ExpenseFilter filter;
  final PaginationRequest pagination;

  ExpenseFilterRequest({required this.filter, required this.pagination});

  Map<String, dynamic> toJson() {
    return {'filter': filter.toJson(), 'pagination': pagination.toJson()};
  }
}

class ExpenseFilter {
  final String? order;
  final String? orderBy;
  final String search;
  final bool getAll;
  final DateTime? fromDate;
  final DateTime? toDate;
  final List<int>? expenseCategoryIds;
  final bool getPending;
  final bool getPaid;
  final bool getPartial;

  ExpenseFilter({
    this.order,
    this.orderBy,
    this.search = '',
    this.getAll = false,
    this.fromDate,
    this.toDate,
    this.expenseCategoryIds,
    this.getPending = false,
    this.getPaid = false,
    this.getPartial = false,

  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'order': order,
      'orderBy': orderBy,
      'search': search,
      'getAll': getAll,
      'fromDate': fromDate?.toIso8601String(),
      'toDate': toDate?.toIso8601String(),
      'getPending': getPending,
      'getPaid': getPaid,
      'getPartial': getPartial,
    };

    if (expenseCategoryIds != null && expenseCategoryIds!.isNotEmpty) {
      map['expenseCategoryIds'] = expenseCategoryIds;
    }

    return map;
  }
}

class PaginationRequest {
  final int page;
  final int limit;

  PaginationRequest({this.page = 1, this.limit = 30});

  Map<String, dynamic> toJson() {
    return {'page': page, 'limit': limit};
  }
}
