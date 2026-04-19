class BranchResponse {
  final List<BranchItem> branches;
  final Pagination pagination;

  BranchResponse({required this.branches, required this.pagination});

  factory BranchResponse.fromJson(Map<String, dynamic> json) {
    return BranchResponse(
      branches: (json['branche'] as List<dynamic>)
          .map((e) => BranchItem.fromJson(e))
          .toList(),
      pagination: Pagination.fromJson(json['pagination']),
    );
  }
}

class BranchItem {
  final int branchId;
  final String branchName;
  final String branchCode;
  final String description;
  final double starRating;
  final String? hotelImageUrl;
  final String countryCode;
  final String telephoneNumber;
  final int roomCount;
  final String email;
  final String gstnumber;
  final bool branchIsActive;
  final int organizationId;
  final String organizationName;
  final String createdDate;
  final String? updatedDate;
  final Address? address;

  BranchItem({
    required this.branchId,
    required this.branchName,
    required this.branchCode,
    required this.description,
    required this.starRating,
    this.hotelImageUrl,
    required this.countryCode,
    required this.telephoneNumber,
    required this.roomCount,
    required this.email,
    required this.gstnumber,
    required this.branchIsActive,
    required this.organizationId,
    required this.organizationName,
    required this.createdDate,
    this.updatedDate,
    this.address,
  });

  factory BranchItem.fromJson(Map<String, dynamic> json) {
    return BranchItem(
      branchId: json['branchId'] ?? 0,
      branchName: json['branchName'] ?? '',
      branchCode: json['branchCode'] ?? '',
      description: json['description'] ?? '',
      starRating: (json['starRating'] ?? 0).toDouble(),
      hotelImageUrl: json['hotelImageUrl'],
      countryCode: json['countryCode'] ?? '',
      telephoneNumber: json['telephoneNumber'] ?? '',
      roomCount: json['roomCount'] ?? 0,
      email: json['email'] ?? '',
      gstnumber: json['gstnumber'] ?? '',
      branchIsActive: json['branchIsActive'] ?? false,
      organizationId: json['organizationId'] ?? 0,
      organizationName: json['organizationName'] ?? '',
      createdDate: json['createdDate'] ?? '',
      updatedDate: json['updatedDate'],
      address: json['address'] != null
          ? Address.fromJson(json['address'])
          : null,
    );
  }
}

class Address {
  final int addressId;
  final int? countryId;
  final String countryName;
  final int? stateId;
  final String stateName;
  final int? cityId;
  final String cityName;
  final String addressLine1;
  final String addressLine2;
  final String addressLine3;
  final String latitude;
  final String longitude;
  final bool isActive;

  Address({
    required this.addressId,
    this.countryId,
    required this.countryName,
    this.stateId,
    required this.stateName,
    this.cityId,
    required this.cityName,
    required this.addressLine1,
    required this.addressLine2,
    required this.addressLine3,
    required this.latitude,
    required this.longitude,
    required this.isActive,
  });

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      addressId: json['addressId'] ?? 0,
      countryId: json['countryId'],
      countryName: json['country'] ?? '',
      stateId: json['stateId'],
      stateName: json['state'] ?? '',
      cityId: json['cityId'],
      cityName: json['city'] ?? '',
      addressLine1: json['addressLine1'] ?? '',
      addressLine2: json['addressLine2'] ?? '',
      addressLine3: json['addressLine3'] ?? '',
      latitude: json['latitude'] ?? '',
      longitude: json['longitude'] ?? '',
      isActive: json['isActive'] ?? false,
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
