class TransactionItem {
  final DateTime date;
  final String? reference;
  final bool isCredit;
  final String type;
  final double credit;
  final double debit;
  final String description;

  TransactionItem({
    required this.date,
    this.reference,
    required this.isCredit,
    required this.type,
    required this.credit,
    required this.debit,
    required this.description,
  });

  factory TransactionItem.fromJson(Map<String, dynamic> json) {
    return TransactionItem(
      date: DateTime.parse(json['date'] as String? ?? ''),
      reference: json['reference'] as String?,
      isCredit: json['isCredit'] as bool? ?? false,
      type: json['type'] as String? ?? 'Unknown',
      credit: (json['credit'] as num?)?.toDouble() ?? 0.0,
      debit: (json['debit'] as num?)?.toDouble() ?? 0.0,
      description: json['description'] as String? ?? '',
    );
  }
}

class TransactionSummary {
  final List<TransactionItem> transactions;
  final double totalCredit;
  final double totalDebit;
  final double balance;

  TransactionSummary({
    required this.transactions,
    required this.totalCredit,
    required this.totalDebit,
    required this.balance,
  });

  factory TransactionSummary.fromJson(Map<String, dynamic> json) {
    return TransactionSummary(
      transactions: ((json['transactions'] as List?) ?? [])
          .map((e) => TransactionItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      totalCredit: (json['totalCredit'] as num?)?.toDouble() ?? 0.0,
      totalDebit: (json['totalDebit'] as num?)?.toDouble() ?? 0.0,
      balance: (json['balance'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
