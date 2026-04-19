class VendorListResponse {
  final List<VendorItem> vendors;
  final Pagination pagination;

  VendorListResponse({required this.vendors, required this.pagination});

  factory VendorListResponse.fromJson(Map<String, dynamic> json) {
    return VendorListResponse(
      vendors: (json['vendors'] as List<dynamic>)
          .map((e) => VendorItem.fromJson(e))
          .toList(),
      pagination: Pagination.fromJson(json['pagination']),
    );
  }
}

class VendorItem {
  final int vendorId;
  final String firstName;
  final String lastName;
  final String companyName;
  final String primaryPhone;
  final String alternatePhone;
  final String primaryEmail;
  final String alternateEmail;
  final String contactPerson;
  final String contactPersonPhone;
  final String panNumber;
  final String gstIn;
  final String paymentTerms;
  final String bankName;
  final String accountNumber;
  final String ifsccode;
  final String accountHolderName;
  final bool status;
  final String createdDate;
  final String updatedDate;
  final String addressDetails;
  final String webSite;
  final bool isMsmeRegistered;

  VendorItem({
    required this.vendorId,
    required this.firstName,
    required this.lastName,
    required this.companyName,
    required this.primaryPhone,
    required this.alternatePhone,
    required this.primaryEmail,
    required this.alternateEmail,
    required this.contactPerson,
    required this.contactPersonPhone,
    required this.panNumber,
    required this.gstIn,
    required this.paymentTerms,
    required this.bankName,
    required this.accountNumber,
    required this.ifsccode,
    required this.accountHolderName,
    required this.status,
    required this.createdDate,
    required this.updatedDate,
    required this.addressDetails,
    required this.webSite,
    required this.isMsmeRegistered,
  });

  factory VendorItem.fromJson(Map<String, dynamic> json) {
    return VendorItem(
      vendorId: json['vendorId'] ?? 0,
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      companyName: json['companyName'] ?? '',
      primaryPhone: json['primaryPhone']?.toString() ?? '',
      alternatePhone: json['alternatePhone']?.toString() ?? '',
      primaryEmail: json['primaryEmail'] ?? '',
      alternateEmail: json['alternateEmail'] ?? '',
      contactPerson: json['contactPerson'] ?? '',
      contactPersonPhone: json['contactPersonPhone']?.toString() ?? '',
      panNumber: json['panNumber'] ?? '',
      gstIn: json['gstIn'] ?? '',
      paymentTerms: json['paymentTerms'] ?? '',
      bankName: json['bankName'] ?? '',
      accountNumber: json['accountNumber'] ?? '',
      ifsccode: json['ifsccode'] ?? '',
      accountHolderName: json['accountHolderName'] ?? '',
      status: json['status'] ?? false,
      createdDate: json['createdDate'] ?? '',
      updatedDate: json['updatedDate'] ?? '',
      addressDetails: json['addressDetails'] ?? '',
      webSite: json['webSite'] ?? '',
      isMsmeRegistered: json['isMsmeRegistered'] ?? false,
    );
  }
}

class Pagination {
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  Pagination({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) {
    return Pagination(
      total: json['total'] ?? 0,
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 20,
      totalPages: json['totalPages'] ?? 1,
    );
  }
}


