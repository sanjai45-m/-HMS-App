class CreateEmployeeModel {
  final int? employeeId;
  final String firstName;
  final String lastName;
  final String designation;
  final String mobileNumber;
  final String email;
  final String photo;
  final int branchId;
  final bool isActive;
  final int employeeTypeId;
  final int departmentId;
  final String gender;
  final String bloodGroup;
  final int organizationId;
  final double? salary;
  final String? salaryType;
  final String? joiningDate;
  final List<Address> addressesJson;
  final List<BankDetail> bankDetailsJson;

  CreateEmployeeModel({
    this.employeeId,
    required this.firstName,
    required this.lastName,
    required this.designation,
    required this.mobileNumber,
    required this.email,
    required this.photo,
    required this.branchId,
    required this.employeeTypeId,
    required this.departmentId,
    required this.gender,
    required this.bloodGroup,
    required this.organizationId,
    required this.salary,
    required this.salaryType,
    required this.joiningDate,
    required this.addressesJson,
    required this.bankDetailsJson, required this.isActive,
  });

  factory CreateEmployeeModel.fromJson(Map<String, dynamic> json) {
    return CreateEmployeeModel(
      employeeId: json['employeeId'],
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      designation: json['designation'] ?? '',
      mobileNumber: json['mobileNumber'] ?? '',
      email: json['email'] ?? '',
      photo: json['photo'] ?? '',
      branchId: json['branchId'] ?? 0,
      employeeTypeId: json['employeeTypeId'] ?? 0,
      departmentId: json['departmentId'] ?? 0,
      gender: json['gender'] ?? '',
      bloodGroup: json['bloodGroup'] ?? '',
      organizationId: json['organizationId'] ?? 0,
      salary: (json['salary'] as num?)?.toDouble(),
      salaryType: json['salaryType'],
      joiningDate: json['joiningDate'],
      isActive: json['isActive'] ,
      addressesJson: (json['addressesJson'] as List<dynamic>?)
          ?.map((e) => Address.fromJson(e as Map<String, dynamic>))
          .toList() ??
          [],
      bankDetailsJson: (json['bankDetailsJson'] as List<dynamic>?)
          ?.map((e) => BankDetail.fromJson(e as Map<String, dynamic>))
          .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return toJsonForApi();
  }

  Map<String, dynamic> toJsonForApi() {
    return {
      if (employeeId != null) 'EmployeeId': employeeId,
      'FirstName': firstName,
      'LastName': lastName,
      'Designation': designation,
      'MobileNumber': mobileNumber,
      'Email': email,
      'Photo': photo,
      'IsActive': isActive,
      'BranchId': branchId,
      'EmployeeTypeId': employeeTypeId,
      'DepartmentId': departmentId,
      'Gender': gender,
      'BloodGroup': bloodGroup,
      'OrganizationId': organizationId,
      'Salary': salary,
      'SalaryType': salaryType,
      'JoiningDate': joiningDate,
      'AddressesJson': addressesJson.map((x) => x.toJson()).toList(),
      'BankDetailsJson': bankDetailsJson.map((x) => x.toJson()).toList(),
    };
  }
}

class Address {
  int? addressId;
  String addressLine1;
  String addressLine2;
  String city;
  String state;
  String country;
  String postalCode;
  String emergencyContactName;
  String emergencyContactRelation;
  String emergencyContactNumber;

  Address({
    this.addressId,
    required this.addressLine1,
    required this.addressLine2,
    required this.city,
    required this.state,
    required this.country,
    required this.postalCode,
    required this.emergencyContactName,
    required this.emergencyContactRelation,
    required this.emergencyContactNumber,
  });

  factory Address.fromJson(Map<String, dynamic> json) => Address(
    addressId: json['AddressId'] ?? json['addressId'],
    addressLine1: json['AddressLine1'] ?? json['addressLine1'] ?? '',
    addressLine2: json['AddressLine2'] ?? json['addressLine2'] ?? '',
    city: json['City'] ?? '',
    state: json['State'] ?? '',
    country: json['Country'] ?? '',
    postalCode: json['PostalCode'] ?? json['postalCode'] ?? '',
    emergencyContactName:
    json['EmergencyContactName'] ?? json['emergencyContactName'] ?? '',
    emergencyContactRelation: json['EmergencyContactRelation'] ??
        json['emergencyContactRelation'] ??
        '',
    emergencyContactNumber: json['EmergencyContactNumber'] ??
        json['emergencyContactNumber'] ??
        '',
  );

  Map<String, dynamic> toJson() => {
    if (addressId != null) 'AddressId': addressId,
    'AddressLine1': addressLine1,
    'AddressLine2': addressLine2,
    'City': city,
    'State': state,
    'Country': country,
    'PostalCode': postalCode,
    'EmergencyContactName': emergencyContactName,
    'EmergencyContactRelation': emergencyContactRelation,
    'EmergencyContactNumber': emergencyContactNumber,
  };
}

class BankDetail {
  int? bankDetailsId;
  String accountHolderName;
  String bankName;
  String branchName;
  String ifscCode;
  String accountNumber;
  String upiId;
  bool isPrimary;

  BankDetail({
    this.bankDetailsId,
    required this.accountHolderName,
    required this.bankName,
    required this.branchName,
    required this.ifscCode,
    required this.accountNumber,
    required this.upiId,
    required this.isPrimary,
  });

  factory BankDetail.fromJson(Map<String, dynamic> json) => BankDetail(
    bankDetailsId: json['BankDetailsId'] ?? json['BankDetailsId'],
    accountHolderName:
    json['AccountHolderName'] ?? json['accountHolderName'] ?? '',
    bankName: json['BankName'] ?? json['bankName'] ?? '',
    branchName: json['BranchName'] ?? json['branchName'] ?? '',
    ifscCode: json['IfscCode'] ?? json['ifscCode'] ?? '',
    accountNumber: json['AccountNumber'] ?? json['accountNumber'] ?? '',
    upiId: json['UpiId'] ?? json['upiId'] ?? '',
    isPrimary: json['IsPrimary'] ?? json['isPrimary'] ?? false,
  );

  Map<String, dynamic> toJson() => {
    if (bankDetailsId != null) 'BankDetailsId': bankDetailsId,
    'AccountHolderName': accountHolderName,
    'BankName': bankName,
    'BranchName': branchName,
    'IfscCode': ifscCode,
    'AccountNumber': accountNumber,
    'UpiId': upiId,
    'IsPrimary': isPrimary,
  };
}