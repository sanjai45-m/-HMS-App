class CreateEmployeeTypeModel{
  final String employeeType;
  final String description;
  final int branchId;

  CreateEmployeeTypeModel({required this.employeeType, required this.description, required this.branchId});

  Map<String, dynamic> toJson() {
    return {
      "employeeType": employeeType,
      "description": description,
      "branchId": branchId,
    };
  }
}