class CreateUserModel {
  final int userTypeId;
  final String userName;
  final String password;
  final String? phone;
  final String mail;
  final int? employeeId;
  final int organizationId;
  final List<int> branchIds;

  CreateUserModel({
    required this.userTypeId,
    required this.userName,
    required this.password,
    this.phone,
    required this.mail,
    this.employeeId,
    required this.organizationId,
    required this.branchIds,
  });

  Map<String, dynamic> toJson() {
    return {
      'userTypeId': userTypeId,
      'userName': userName,
      'password': password,
      'phone': phone,
      'mail': mail,
      'employeeId': employeeId,
      'organizationId': organizationId,
      'branchIds': branchIds,
    };
  }
}