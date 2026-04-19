class EmployeeModel {
  final int employeeId;
  final String? firstName;
  final String? lastName;
  final String? designation;
  final String? mobileNumber;
  final String? email;
  final String? photoUrl;
  final int? branchId;
  final String? branchName;
  final int? employeeTypeId;
  final String? employeeTypeName;
  final int? departmentId;
  final String? departmentName;
  final String? gender;
  final String? bloodGroup;
  final int? organizationId;
  final String? organizationName;
  final bool isActive;
  final List<AddressModel> addresses;
  final String? employeeCode;
  final List<BankDetailModel> bankDetails;
  final List<DocumentModel> documents;
  final double? salary;
  final String? salaryType;
  final String? joiningDate;
  final String? createdDate;
  final String? updatedDate;




  EmployeeModel({
    required this.employeeId,
    this.firstName,
    this.lastName,
    this.designation,
    this.mobileNumber,
    this.email,
    this.photoUrl,
    this.branchId,
    this.branchName,
    this.employeeTypeId,
    this.employeeTypeName,
    this.departmentId,
    this.departmentName,
    this.gender,
    this.bloodGroup,
    this.organizationId,
    this.organizationName,
    this.isActive = false,
    List<AddressModel>? addresses,
    this.employeeCode,
    List<BankDetailModel>? bankDetails,
    List<DocumentModel>? documents,
    this.salary, // Added parameter
    this.salaryType, // Added parameter
    this.joiningDate, this.createdDate, this.updatedDate, // Added parameter
  }) : addresses = addresses ?? [],
       bankDetails = bankDetails ?? [],
       documents = documents ?? [];

  factory EmployeeModel.fromJson(Map<String, dynamic> json) {
    return EmployeeModel(
      employeeId: json['employeeId'] ?? 0,
      firstName: json['firstName'],
      lastName: json['lastName'],
      designation: json['designation'],
      mobileNumber: json['mobileNumber'],
      email: json['email'],
      photoUrl: json['photoUrl'],
      branchId: json['branchId'],
      branchName: json['branchName'],
      employeeTypeId: json['employeeTypeId'],
      employeeTypeName: json['employeeTypeName'],
      departmentId: json['departmentId'],
      departmentName: json['departmentName'],
      gender: json['gender'],
      bloodGroup: json['bloodGroup'],
      organizationId: json['organizationId'],
      organizationName: json['organizationName'],
      isActive: json['isActive'] ?? false,
      addresses:
          (json['addresses'] as List<dynamic>?)
              ?.map((e) => AddressModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      employeeCode: json['employeeCode'],
      bankDetails:
          (json['bankDetails'] as List<dynamic>?)
              ?.map((e) => BankDetailModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      documents:
          (json['documents'] as List<dynamic>?)
              ?.map((e) => DocumentModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      salary: json['salary'] != null
          ? double.tryParse(json['salary'].toString())
          : null, // Added
      salaryType:
          json['salaryType'] != null && json['salaryType'].toString().isNotEmpty
          ? json['salaryType'].toString().trim()
          : null, // Ensure it's null if empty to match initial state
      joiningDate: json['joiningDate'], // Added
      createdDate: json['createdDate'],
      updatedDate: json['updatedDate'],

    );
  }

  Map<String, dynamic> toJson() {
    return {
      'employeeId': employeeId,
      'firstName': firstName,
      'lastName': lastName,
      'designation': designation,
      'mobileNumber': mobileNumber,
      'email': email,
      'photoUrl': photoUrl,
      'branchId': branchId,
      'branchName': branchName,
      'employeeTypeId': employeeTypeId,
      'employeeTypeName': employeeTypeName,
      'departmentId': departmentId,
      'departmentName': departmentName,
      'gender': gender,
      'bloodGroup': bloodGroup,
      'organizationId': organizationId,
      'organizationName': organizationName,
      'isActive': isActive,
      'addresses': addresses.map((e) => e.toJson()).toList(),
      'employeeCode': employeeCode,
      'bankDetails': bankDetails.map((e) => e.toJson()).toList(),
      'documents': documents.map((e) => e.toJson()).toList(),
      'salary': salary,
      'salaryType': salaryType,
      'joiningDate': joiningDate,
      'createdDate': createdDate,
      'updatedDate': updatedDate,
    };
  }
}

class DocumentModel {
  final int documentId;
  final String? filePath;
  final String? fileName;

  DocumentModel({required this.documentId, this.filePath, this.fileName});

  factory DocumentModel.fromJson(Map<String, dynamic> json) {
    return DocumentModel(
      documentId: json['documentId'] ?? 0,
      filePath: json['filePath'],
      fileName: json['fileName'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'documentId': documentId,
      'filePath': filePath,
      'fileName': fileName,
    };
  }
}

class AddressModel {
  final int addressId;
  final int? countryId;
  final String? countryName;
  final int? stateId;
  final String? stateName;
  final int? cityId;
  final String? cityName;
  final String? addressLine1;
  final String? addressLine2;
  final String? addressLine3;
  final String? latitude;
  final String? longitude;
  final bool isActive;
  final String? emergencyContactName;
  final String? countryCode;
  final String? emergencyContactNumber;

  AddressModel({
    required this.addressId,
    this.countryId,
    this.countryName,
    this.stateId,
    this.stateName,
    this.cityId,
    this.cityName,
    this.addressLine1,
    this.addressLine2,
    this.addressLine3,
    this.latitude,
    this.longitude,
    this.isActive = false,
    this.emergencyContactName,
    this.countryCode,
    this.emergencyContactNumber,
  });

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      addressId: json['addressId'] ?? 0,
      countryId: json['countryId'],
      countryName: json['country'],
      stateId: json['stateId'],
      stateName: json['state'],
      cityId: json['cityId'],
      cityName: json['city'],
      addressLine1: json['addressLine1'],
      addressLine2: json['addressLine2'],
      addressLine3: json['addressLine3'],
      latitude: json['latitude'],
      longitude: json['longitude'],
      isActive: json['isActive'] ?? false,
      emergencyContactName: json['emergencyContactName'],
      countryCode: json['countryCode'],
      emergencyContactNumber: json['emergencyContactNumber'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'addressId': addressId,
      'countryId': countryId,
      'countryName': countryName,
      'stateId': stateId,
      'stateName': stateName,
      'cityId': cityId,
      'cityName': cityName,
      'addressLine1': addressLine1,
      'addressLine2': addressLine2,
      'addressLine3': addressLine3,
      'latitude': latitude,
      'longitude': longitude,
      'isActive': isActive,
      'emergencyContactName': emergencyContactName,
      'countryCode': countryCode,
      'emergencyContactNumber': emergencyContactNumber,
    };
  }
}

class BankDetailModel {
  final int? bankId;
  final String? accountNumber;
  final String? accountHolderName;
  final String? accountName;
  final String? bankName;
  final String? ifsc;
  final String? branchName;
  final String? upiId;

  BankDetailModel({
    this.bankId,
    this.accountNumber,
    this.accountHolderName,
    this.accountName,
    this.bankName,
    this.ifsc,
    this.branchName,
    this.upiId,
  });

  factory BankDetailModel.fromJson(Map<String, dynamic> json) {
    return BankDetailModel(
      bankId: json['bankDetailId'],
      accountNumber: json['accountNumber'],
      accountHolderName: json['accountHolderName'],
      accountName: json['accountName'],
      bankName: json['bankName'],
      ifsc: json['ifscCode'],
      branchName: json['branchName'],
      upiId: json['upiId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bankDetailId': bankId,
      'accountNumber': accountNumber,
      'accountHolderName': accountHolderName,
      'accountName': accountName,
      'bankName': bankName,
      'ifscCode': ifsc,
      'branchName': branchName,
      'upiId': upiId,
    };
  }
}

// Update your EmployeeModel and related classes

class EmployeeListResponse {
  final EmployeeData data;

  EmployeeListResponse({required this.data});

  factory EmployeeListResponse.fromJson(Map<String, dynamic> json) {
    return EmployeeListResponse(
      data: EmployeeData.fromJson(json['data'] ?? json),
    );
  }
}

class EmployeeData {
  final List<EmployeeModel> employees;
  final PaginationInfo pagination;

  EmployeeData({required this.employees, required this.pagination});

  factory EmployeeData.fromJson(Map<String, dynamic> json) {
    return EmployeeData(
      employees:
          (json['employees'] as List<dynamic>?)
              ?.map((e) => EmployeeModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      pagination: PaginationInfo.fromJson(json['pagination'] ?? {}),
    );
  }
}

class PaginationInfo {
  final int pageNumber;
  final int pageSize;
  final int totalCount;
  final int totalPages;
  final bool hasPrevious;
  final bool hasNext;

  PaginationInfo({
    required this.pageNumber,
    required this.pageSize,
    required this.totalCount,
    required this.totalPages,
    required this.hasPrevious,
    required this.hasNext,
  });

  factory PaginationInfo.fromJson(Map<String, dynamic> json) {
    return PaginationInfo(
      pageNumber:
          json['pageNumber'] ?? json['page'] ?? 1, // Support both field names
      pageSize:
          json['pageSize'] ?? json['limit'] ?? 10, // Support both field names
      totalCount: json['totalCount'] ?? 0,
      totalPages: json['totalPages'] ?? 0,
      hasPrevious: json['hasPrevious'] ?? false,
      hasNext: json['hasNext'] ?? false,
    );
  }
}

class EmployeeFilter {
  final bool? status;
  final int? departmentId;
  final int? branchId;
  final String? searchTerm;
  final String? fromDate;
  final String? toDate;
  final String? orderBy;
  final String? order;
  final bool? getAll;

  EmployeeFilter({
    this.status,
    this.departmentId,
    this.branchId,
    this.searchTerm,
    this.fromDate,
    this.toDate,
    this.orderBy,
    this.order,
    this.getAll,
  });

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'departmentId': departmentId,
      'branchId': branchId,
      'searchTerm': searchTerm,
      'fromDate': fromDate,
      'toDate': toDate,
      'orderBy': orderBy,
      'order': order,
      'getAll': getAll,
    };
  }
}

class PaginationRequest {
  final int pageNumber;
  final int pageSize;
  final String? searchTerm;
  final String? fromDate;
  final String? toDate;
  final String? orderBy;
  final String? order;
  final bool? getAll;

  PaginationRequest({
    this.pageNumber = 1,
    this.pageSize = 10,
    this.searchTerm,
    this.fromDate,
    this.toDate,
    this.orderBy,
    this.order,
    this.getAll = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'pageNumber': pageNumber,
      'pageSize': pageSize,
      'searchTerm': searchTerm,
      'fromDate': fromDate,
      'toDate': toDate,
      'orderBy': orderBy,
      'order': order,
      'getAll': getAll,
    };
  }
}
