// employee_type_model.dart
class EmployeeTypeResponse {
  final List<EmployeeType> employeeType;

  EmployeeTypeResponse({required this.employeeType});

  factory EmployeeTypeResponse.fromJson(Map<String, dynamic> json) {
    return EmployeeTypeResponse(
      employeeType: (json['employeeType'] as List)
          .map((e) => EmployeeType.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'employeeType': employeeType.map((e) => e.toJson()).toList(),
    };
  }
}

class EmployeeType {
  final int employeeTypeId;
  final String employeeType;
  final String description;
  final bool status;
  final int branchId;
  final String branchName;

  EmployeeType({
    required this.employeeTypeId,
    required this.employeeType,
    required this.description,
    required this.status,
    required this.branchId,
    required this.branchName,
  });

  factory EmployeeType.fromJson(Map<String, dynamic> json) {
    return EmployeeType(
      employeeTypeId: json['employeeTypeId'],
      employeeType: json['employeeType'],
      description: json['description'] ?? '',
      status: json['status'],
      branchId: json['branchId'],
      branchName: json['branchName'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'employeeTypeId': employeeTypeId,
      'employeeType': employeeType,
      'description': description,
      'status': status,
      'branchId': branchId,
      'branchName': branchName,
    };
  }
}
