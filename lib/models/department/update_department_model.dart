class UpdateDepartmentModel {
  final int departmentId;
  final String department;
  final String description;
  final bool status;
  final int branchId;
  final int contactNumber;
  final String email;

  UpdateDepartmentModel({
    required this.departmentId,
    required this.department,
    required this.description,
    required this.status,
    required this.branchId,
    required this.contactNumber,
    required this.email,
  });


  Map<String, dynamic> toJson() {
    return {
      'departmentId': departmentId,
      'department': department,
      'description': description,
      'status': status,
      'branchId': branchId,
      'contactNumber': contactNumber,
      'email': email,
    };
  }
}
class UpdateDepartmentResponse {
  final String message;
  final dynamic data;

  UpdateDepartmentResponse({
    required this.message,
    required this.data,
  });

  factory UpdateDepartmentResponse.fromJson(Map<String, dynamic> json) {
    return UpdateDepartmentResponse(
      message: json['message'] ?? 'Success',
      data: json['data'],
    );
  }
}