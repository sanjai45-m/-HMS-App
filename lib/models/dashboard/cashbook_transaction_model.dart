import 'dart:convert';

CashBookTransactionResponse cashBookTransactionResponseFromJson(String str) =>
    CashBookTransactionResponse.fromJson(json.decode(str));

String cashBookTransactionResponseToJson(CashBookTransactionResponse data) =>
    json.encode(data.toJson());

class CashBookTransactionResponse {
  List<CashBookTransaction> data;
  double openingBalance;
  double closingBalance;

  CashBookTransactionResponse({
    required this.data,
    required this.openingBalance,
    required this.closingBalance,
  });

  factory CashBookTransactionResponse.fromJson(Map<String, dynamic> json) =>
      CashBookTransactionResponse(
        data: List<CashBookTransaction>.from(
            json["data"].map((x) => CashBookTransaction.fromJson(x))),
        openingBalance: json["openingBalance"]?.toDouble() ?? 0.0,
        closingBalance: json["closingBalance"]?.toDouble() ?? 0.0,
      );

  Map<String, dynamic> toJson() => {
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
    "openingBalance": openingBalance,
    "closingBalance": closingBalance,
  };
}

class CashBookTransaction {
  int cashBookTransactionId;
  DateTime enteredDate;
  double amount;
  String paymentType;
  String purpose;
  double runningBalance;
  DateTime createdDate;

  CashBookTransaction({
    required this.cashBookTransactionId,
    required this.enteredDate,
    required this.amount,
    required this.paymentType,
    required this.purpose,
    required this.runningBalance,
    required this.createdDate,
  });

  factory CashBookTransaction.fromJson(Map<String, dynamic> json) =>
      CashBookTransaction(
        cashBookTransactionId: json["cashBookTransactionId"],
        enteredDate: DateTime.parse(json["enteredDate"]),
        amount: json["amount"]?.toDouble() ?? 0.0,
        paymentType: json["paymentType"],
        purpose: json["purpose"],
        runningBalance: json["runningBalance"]?.toDouble() ?? 0.0,
        createdDate: DateTime.parse(json["createdDate"]),
      );

  Map<String, dynamic> toJson() => {
    "cashBookTransactionId": cashBookTransactionId,
    "enteredDate":
    "${enteredDate.year.toString().padLeft(4, '0')}-${enteredDate.month.toString().padLeft(2, '0')}-${enteredDate.day.toString().padLeft(2, '0')}",
    "amount": amount,
    "paymentType": paymentType,
    "purpose": purpose,
    "runningBalance": runningBalance,
    "createdDate": createdDate.toIso8601String(),
  };
}