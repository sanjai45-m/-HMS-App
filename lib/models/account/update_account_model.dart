class UpdateAccountModel {
  final int accountId;
  final String bankName;
  final String bankAccountNo;
  final String bankNickName;
  final bool status;
  final String bankImage;
  final bool removeBankImage;

  UpdateAccountModel({
    required this.accountId,
    required this.bankName,
    required this.bankAccountNo,
    required this.bankNickName,
    required this.status,
    required this.bankImage,
    required this.removeBankImage,
  });

  Map<String, dynamic> toJson() {
    return {
      "accountId": accountId,
      "bankName": bankName,
      "bankAccountNo": bankAccountNo,
      "bankNickName": bankNickName,
      "status": status,
      "bankImage": bankImage,
      "removeBankImage": removeBankImage,
    };
  }
}
