class ExpenseModel {
  final int expenseCategoryId;
  final DateTime date;
  final String paymentMethod;
  final double amount;
  final String notes;
  final List<ExpenseDocument> documents;

  ExpenseModel({
    required this.expenseCategoryId,
    required this.date,
    required this.paymentMethod,
    required this.amount,
    required this.notes,
    required this.documents,
  });

  factory ExpenseModel.fromJson(Map<String, dynamic> json) {
    return ExpenseModel(
      expenseCategoryId: json['expenseCategoryId'],
      date: DateTime.parse(json['date']),
      paymentMethod: json['paymentMethod'],
      amount: json['amount']?.toDouble() ?? 0.0,
      notes: json['notes'] ?? '',
      documents: (json['documents'] as List<dynamic>?)
          ?.map((doc) => ExpenseDocument.fromJson(doc))
          .toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'expenseCategoryId': expenseCategoryId,
      'date': date.toIso8601String(),
      'paymentMethod': paymentMethod,
      'amount': amount,
      'notes': notes,
      'documents': documents.map((doc) => doc.toJson()).toList(),
    };
  }
}

class ExpenseDocument {
  final int docId;
  final String document;

  ExpenseDocument({
    required this.docId,
    required this.document,
  });

  factory ExpenseDocument.fromJson(Map<String, dynamic> json) {
    return ExpenseDocument(
      docId: json['docId'],
      document: json['document'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'docId': docId,
      'document': document,
    };
  }
}