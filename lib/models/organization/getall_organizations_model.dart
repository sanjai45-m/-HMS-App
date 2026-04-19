class GetAllOrganizationsResponse {
  final String message;
  final List<OrganizationModel> organizations;

  GetAllOrganizationsResponse({
    required this.message,
    required this.organizations,
  });

  factory GetAllOrganizationsResponse.fromJson(Map<String, dynamic> json) {
    return GetAllOrganizationsResponse(
      message: json['message'] ?? '',
      organizations: (json['organization'] as List<dynamic>)
          .map((e) => OrganizationModel.fromJson(e))
          .toList(),
    );
  }
}

class OrganizationModel {
  final int organizationId;
  final String organizationName;
  final String organizationType;
  final DateTime startDate;
  final DateTime endDate;
  final int branchCount;
  final int userCount;
  final int roomCount;
  final String? websiteurl;
  final int? contactNo;
  final String? email;
  final String? socialMediaLink;
  final String? hotelLogo;
  final DateTime? createdDate;
  final DateTime? updatedDate;
  final bool status;

  OrganizationModel({
    required this.organizationId,
    required this.organizationName,
    required this.organizationType,
    required this.startDate,
    required this.endDate,
    required this.branchCount,
    required this.userCount,
    required this.roomCount,
    this.websiteurl,
    this.contactNo,
    this.email,
    this.socialMediaLink,
    this.hotelLogo,
    this.createdDate,
    this.updatedDate,
    required this.status,
  });

  factory OrganizationModel.fromJson(Map<String, dynamic> json) {
    return OrganizationModel(
      organizationId: json['organizationId'] ?? 0,
      organizationName: json['organizationName'] ?? '',
      organizationType: json['organizationType'] ?? '',
      startDate: DateTime.parse(json['startDate']),
      endDate: DateTime.parse(json['endDate']),
      branchCount: json['branchCount'] ?? 0,
      userCount: json['userCount'] ?? 0,
      roomCount: json['roomCount'] ?? 0,
      websiteurl: json['websiteurl'],
      contactNo: json['contactNo'],
      email: json['email'],
      socialMediaLink: json['socialMediaLink'],
      hotelLogo: json['hotelLogo'],
      createdDate: json['createdDate'] != null
          ? DateTime.parse(json['createdDate'])
          : null,
      updatedDate: json['updatedDate'] != null
          ? DateTime.parse(json['updatedDate'])
          : null,
      status: json['status'] ?? false,
    );
  }

}
