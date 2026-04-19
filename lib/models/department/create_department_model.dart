class CreateDepartmentRequest {
  final String department;
  final String description;
  final int branchId;
  final String? departmentCode;
  final String? contactNumber;
  final String? email;

  CreateDepartmentRequest({
    required this.department,
    required this.description,
    required this.branchId,
    this.departmentCode,
    this.contactNumber,
    this.email,
  });

  Map<String, dynamic> toJson() {
    return {
      'department': department,
      'description': description,
      'branchId': branchId,
      'departmentCode': departmentCode,
      'contactNumber': contactNumber,
      'email': email,
    }..removeWhere((key, value) => value == null);
  }
}

class CreateDepartmentResponse {
  final String message;
  final dynamic data; // Can be adjusted based on actual API response

  CreateDepartmentResponse({
    required this.message,
    required this.data,
  });

  factory CreateDepartmentResponse.fromJson(Map<String, dynamic> json) {
    return CreateDepartmentResponse(
      message: json['message'] ?? 'Success',
      data: json['data'],
    );
  }
}