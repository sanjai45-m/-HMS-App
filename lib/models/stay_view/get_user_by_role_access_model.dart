class GetUserByRoleAccessModel{
  final int userId;
  final String userName;
  final int userTypeId;
  final String userType;

  GetUserByRoleAccessModel({required this.userId,required this.userName,required this.userTypeId,
    required  this.userType});

  factory GetUserByRoleAccessModel.fromJson(Map<String, dynamic> json) {
    return GetUserByRoleAccessModel(
      userId: json["userId"],
      userName: json["userName"],
      userTypeId: json["userTypeId"],
      userType: json["userType"],);
  }





}