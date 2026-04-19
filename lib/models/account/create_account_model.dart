class CreateAccountModel {
  final String bankName;
  final String bankAccountNo;
  final String bankNickName;
  final String bankImage;


  CreateAccountModel({
    required this.bankName,
    required this.bankAccountNo,
    required this.bankNickName,
    required this.bankImage
  });

  Map<String, dynamic> toJson() {
    return {
      "bankName": bankName,
      "bankAccountNo": bankAccountNo,
      "bankNickName": bankNickName,
      "bankImage": bankImage,
    };
  }
}
