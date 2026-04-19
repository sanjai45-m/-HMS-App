class UpdateUserModel {
  final int userId;
  final int userTypeId;
  final String userName;
  final String? phone;
  final String mail;
  final String? image;
  final int? employeeId;
  final int organizationId;
  final List<int> branchIds;
  final bool status;

  UpdateUserModel({
    required this.userId,
    required this.userTypeId,
    required this.userName,
    this.phone,
    required this.mail,
    this.image,
    this.employeeId,
    required this.organizationId,
    required this.branchIds,
    required this.status,
  });

  // Convert to form-data fields (no JSON needed for multipart request)
  Map<String, String> toFormFields() {
    final fields = <String, String>{
      'UserId': userId.toString(),
      'UserName': userName,
      'Mail': mail,
      'UserTypeId': userTypeId.toString(),
      'OrganizationId': organizationId.toString(),
      'Status': status.toString(),
    };

    // Add optional fields if they exist
    if (phone != null && phone!.isNotEmpty) {
      fields['Phone'] = phone!;
    }

    if (employeeId != null && employeeId != 0) {
      fields['EmployeeId'] = employeeId.toString();
    }

    // Add branch IDs as comma-separated string
    if (branchIds.isNotEmpty) {
      fields['BranchIds'] = branchIds.join(',');
    }

    return fields;
  }
}
