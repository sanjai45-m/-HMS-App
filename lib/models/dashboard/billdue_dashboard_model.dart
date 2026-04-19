class BillDueResponse {
  final BillDueDetails details;

  BillDueResponse({
    required this.details,
  });

  factory BillDueResponse.fromJson(Map<String, dynamic> json) {
    return BillDueResponse(
      details: BillDueDetails.fromJson(json['details'] ?? {}),
    );
  }
}


class BillDueDetails {
  final List<PurchaseDue> purchaseDues;
  final List<ExpenseDue> expenseDues;

  BillDueDetails({
    required this.purchaseDues,
    required this.expenseDues,
  });

  factory BillDueDetails.fromJson(Map<String, dynamic> json) {
    return BillDueDetails(
      purchaseDues: (json['purchaseDues'] as List<dynamic>? ?? [])
          .map((e) => PurchaseDue.fromJson(e))
          .toList(),
      expenseDues: (json['expenseDues'] as List<dynamic>? ?? [])
          .map((e) => ExpenseDue.fromJson(e))
          .toList(),
    );
  }
}
class ExpenseDue {
  final int expenseId;
  final int expenseCategoryId;
  final String expenseCategoryName;
  final double dueAmount;
  final String dueDate;
  final double totalAmount;

  ExpenseDue({
    required this.expenseId,
    required this.expenseCategoryId,
    required this.expenseCategoryName,
    required this.dueAmount,
    required this.dueDate,
    required this.totalAmount,
  });

  factory ExpenseDue.fromJson(Map<String, dynamic> json) {
    return ExpenseDue(
      expenseId: json['expenseId'] ?? 0,
      expenseCategoryId: json['expenseCategoryId'] ?? 0,
      expenseCategoryName: json['expenseCategoryName'] ?? '',
      dueAmount: (json['dueAmount'] ?? 0).toDouble(),
      dueDate: json['dueDate'] ?? '',
      totalAmount: (json['totalAmount'] ?? 0).toDouble(),

    );
  }
}
class PurchaseDue {
  final int purchaseId;
  final String purchaseNumber;
  final double dueAmount;

  final String dueDate;

  PurchaseDue({
    required this.purchaseId,
    required this.purchaseNumber,
    required this.dueAmount,
    required this.dueDate,
  });

  factory PurchaseDue.fromJson(Map<String, dynamic> json) {
    return PurchaseDue(
      purchaseId: json['purchaseId'] ?? 0,
      purchaseNumber: json['purchaseNumber'] ?? '',
      dueAmount: (json['dueAmount'] ?? 0).toDouble(),
      dueDate: json['dueDate'] ?? '',
    );
  }
}
