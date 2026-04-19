class UpdateEmployeeTypeModel{
  final int employeeTypeId;
  final String employeeType;
  final String description;
  final bool status;
  final int branchId;

  UpdateEmployeeTypeModel( {required this.employeeTypeId,required this.employeeType, required this.status,
    required this.description, required this.branchId});

  Map<String, dynamic> toJson() {
    return {
      "employeeTypeId": employeeTypeId,
      "employeeType": employeeType,
      "description": description,
      "status": status,
      "branchId": branchId,
    };
  }
}