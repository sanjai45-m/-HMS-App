
class AccountDashboardModel {
  final AccountDetails accountDetails;

  AccountDashboardModel({
    required this.accountDetails,
  });

  factory AccountDashboardModel.fromJson(Map<String, dynamic> json) {
    return AccountDashboardModel(
      accountDetails: AccountDetails.fromJson(json['accountDetails']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'accountDetails': accountDetails.toJson(),
    };
  }
}

class AccountDetails {
  final int accountId;
  final String bankName;
  final String bankAccountNo;
  final String bankNickName;
  final double balance;
  final String bankImagePath;
  final double openingBalance;
  final double closingBalance;
  final bool status;
  final DateTime createdDate;
  final DateTime? updatedDate;

  AccountDetails({
    required this.accountId,
    required this.bankName,
    required this.bankAccountNo,
    required this.bankNickName,
    required this.balance,
    required this.bankImagePath,
    required this.openingBalance,
    required this.closingBalance,
    required this.status,
    required this.createdDate,
    this.updatedDate,
  });

  factory AccountDetails.fromJson(Map<String, dynamic> json) {
    return AccountDetails(
      accountId: json['accountId'] ?? 0,
      bankName: json['bankName'] ?? '',
      bankAccountNo: json['bankAccountNo'] ?? '',
      bankNickName: json['bankNickName'] ?? '',
      balance: (json['balance'] as num?)?.toDouble() ?? 0.0,
      bankImagePath: json['bankImagePath'] ?? '',
      openingBalance: (json['openingBalance'] as num?)?.toDouble() ?? 0.0,
      closingBalance: (json['closingBalance'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] ?? false,
      createdDate: DateTime.parse(json['createdDate'] ?? DateTime.now().toIso8601String()),
      updatedDate: json['updatedDate'] != null
          ? DateTime.parse(json['updatedDate'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'accountId': accountId,
      'bankName': bankName,
      'bankAccountNo': bankAccountNo,
      'bankNickName': bankNickName,
      'balance': balance,
      'bankImagePath': bankImagePath,
      'openingBalance': openingBalance,
      'closingBalance': closingBalance,
      'status': status,
      'createdDate': createdDate.toIso8601String(),
      'updatedDate': updatedDate?.toIso8601String(),
    };
  }
}