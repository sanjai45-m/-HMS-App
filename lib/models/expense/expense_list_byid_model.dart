class ExpenseListByIdResponse {
  final ExpenseData data;

  ExpenseListByIdResponse({required this.data});

  factory ExpenseListByIdResponse.fromJson(Map<String, dynamic> json) {
    return ExpenseListByIdResponse(
      data: ExpenseData.fromJson(json['data']),
    );
  }
}

class ExpenseData {
  final List<Expense> expenses;

  ExpenseData({required this.expenses,});

  factory ExpenseData.fromJson(Map<String, dynamic> json) {
    return ExpenseData(
      expenses: (json['expense'] as List)
          .map((e) => Expense.fromJson(e))
          .toList(),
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
  final String paymentMethod;
  final double amount;
  final double totalPaid;
  final double pendingAmount;
  final String? paymentStatus;
  final String notes;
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
    required this.paymentMethod,
    required this.amount,
    required this.totalPaid,
    required this.pendingAmount,
    required this.paymentStatus,
    required this.notes,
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
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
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
