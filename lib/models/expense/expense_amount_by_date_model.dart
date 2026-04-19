class ExpenseAmountByDateResponse {
  final List<ExpenseAmountByDate> items;

  ExpenseAmountByDateResponse({required this.items});

  factory ExpenseAmountByDateResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>?;

    return ExpenseAmountByDateResponse(
      items: (data?['expenseAmountByDates'] as List<dynamic>? ?? [])
          .map((e) => ExpenseAmountByDate.fromJson(e))
          .toList(),
    );
  }
}

class ExpenseAmountByDate {
  final String date;
  final double totalAmount;
  final double pendingAmount;
  final double paidAmount;

  ExpenseAmountByDate({
    required this.date,
    required this.totalAmount,
    required this.pendingAmount,
    required this.paidAmount,
  });

  factory ExpenseAmountByDate.fromJson(Map<String, dynamic> json) {
    return ExpenseAmountByDate(
      date: json['date'] ?? '',
      totalAmount: (json['totalAmount'] ?? 0).toDouble(),
      pendingAmount: (json['pendingAmount'] ?? 0).toDouble(),
      paidAmount: (json['paidAmount'] ?? 0).toDouble(),
    );
  }
}

class ExpenseAmountRequestFilter {
  final DateTime? fromDate;
  final DateTime? toDate;
  final List<int>? expenseCategoryIds;
  final bool getPending;
  final bool getPaid;
  final bool getPartial;

  ExpenseAmountRequestFilter({
    this.fromDate,
    this.toDate,
    this.expenseCategoryIds,
    this.getPending = false,
    this.getPaid = false,
    this.getPartial = false,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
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
