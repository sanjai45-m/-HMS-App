import 'dart:io';

class UpdateOrganizationModel {
  final int contactNo;
  final int userCount;
  final DateTime endDate;
  final int branchCount;
  final String organizationType;
  final int organizationId;
  final bool removeLogo;
  final DateTime startDate;
  final String socialMediaLink;
  final bool status;
  final int roomCount;
  final String websiteUrl;
  final String email;
  final String organizationName;
  final File? hotelLogo;

  UpdateOrganizationModel({
    required this.contactNo,
    required this.userCount,
    required this.endDate,
    required this.branchCount,
    required this.organizationType,
    required this.organizationId,
    required this.removeLogo,
    required this.startDate,
    required this.socialMediaLink,
    required this.status,
    required this.roomCount,
    required this.websiteUrl,
    required this.email,
    required this.organizationName,
    this.hotelLogo,
  });

  // Convert to multipart request
  Future<Map<String, dynamic>> toFormData() async {
    final formData = <String, String>{
      'ContactNo': contactNo.toString(),
      'UserCount': userCount.toString(),
      'EndDate': endDate.toIso8601String(),
      'BranchCount': branchCount.toString(),
      'OrganizationType': organizationType,
      'OrganizationId': organizationId.toString(),
      'RemoveLogo': removeLogo.toString(),
      'StartDate': startDate.toIso8601String(),
      'SocialMediaLink': socialMediaLink,
      'Status': status.toString(),
      'RoomCount': roomCount.toString(),
      'Websiteurl': websiteUrl,
      'Email': email,
      'OrganizationName': organizationName,
    };

    // Handle file
    final multipartData = <String, dynamic>{};
    multipartData.addAll(formData);

    if (hotelLogo != null) {
      multipartData['HotelLogo'] = hotelLogo;
    } else {
      multipartData['HotelLogo'] = '';
    }

    return multipartData;
  }

  // Factory constructor to create model from JSON
  factory UpdateOrganizationModel.fromJson(Map<String, dynamic> json) {
    // Parse dates from ISO string format
    DateTime parseDate(dynamic dateValue) {
      if (dateValue == null) return DateTime.now();
      if (dateValue is DateTime) return dateValue;
      if (dateValue is String) {
        try {
          return DateTime.parse(dateValue);
        } catch (e) {
          // Try alternative formats if needed
          return DateTime.now();
        }
      }
      return DateTime.now();
    }

    // Parse boolean values
    bool parseBool(dynamic boolValue) {
      if (boolValue == null) return false;
      if (boolValue is bool) return boolValue;
      if (boolValue is String) {
        return boolValue.toLowerCase() == 'true' || boolValue == '1';
      }
      if (boolValue is int) return boolValue == 1;
      return false;
    }

    // Parse integer values
    int parseInt(dynamic intValue) {
      if (intValue == null) return 0;
      if (intValue is int) return intValue;
      if (intValue is String) {
        return int.tryParse(intValue) ?? 0;
      }
      if (intValue is double) return intValue.toInt();
      return 0;
    }

    // Parse string values
    String parseString(dynamic stringValue) {
      if (stringValue == null) return '';
      return stringValue.toString();
    }

    return UpdateOrganizationModel(
      contactNo: parseInt(json['ContactNo']),
      userCount: parseInt(json['UserCount']),
      endDate: parseDate(json['EndDate']),
      branchCount: parseInt(json['BranchCount']),
      organizationType: parseString(json['OrganizationType']),
      organizationId: parseInt(json['OrganizationId']),
      removeLogo: parseBool(json['RemoveLogo']),
      startDate: parseDate(json['StartDate']),
      socialMediaLink: parseString(json['SocialMediaLink']),
      status: parseBool(json['Status']),
      roomCount: parseInt(json['RoomCount']),
      websiteUrl: parseString(json['Websiteurl'] ?? json['WebsiteUrl']),
      email: parseString(json['Email']),
      organizationName: parseString(json['OrganizationName']),
      // Note: hotelLogo is not typically included in JSON responses,
      // as it's a file. This would need to be handled separately.
      hotelLogo: null,
    );
  }

  // Alternative fromJson for API responses (when organization data is nested)
  factory UpdateOrganizationModel.fromApiResponse(Map<String, dynamic> json) {
    // Check if data is nested under a 'data' or 'result' key
    final data = json['data'] ?? json['result'] ?? json;

    return UpdateOrganizationModel.fromJson(data);
  }

  // For JSON serialization (if needed for other APIs)
  Map<String, dynamic> toJson() {
    return {
      'ContactNo': contactNo,
      'UserCount': userCount,
      'EndDate': endDate.toIso8601String(),
      'BranchCount': branchCount,
      'OrganizationType': organizationType,
      'OrganizationId': organizationId,
      'RemoveLogo': removeLogo,
      'StartDate': startDate.toIso8601String(),
      'SocialMediaLink': socialMediaLink,
      'Status': status,
      'RoomCount': roomCount,
      'Websiteurl': websiteUrl,
      'Email': email,
      'OrganizationName': organizationName,
      // Note: hotelLogo is not included in JSON as it's a File object
      // File objects need to be handled separately in multipart requests
    };
  }

  // Copy with method
  UpdateOrganizationModel copyWith({
    int? contactNo,
    int? userCount,
    DateTime? endDate,
    int? branchCount,
    String? organizationType,
    int? organizationId,
    bool? removeLogo,
    DateTime? startDate,
    String? socialMediaLink,
    bool? status,
    int? roomCount,
    String? websiteUrl,
    String? email,
    String? organizationName,
    File? hotelLogo,
  }) {
    return UpdateOrganizationModel(
      contactNo: contactNo ?? this.contactNo,
      userCount: userCount ?? this.userCount,
      endDate: endDate ?? this.endDate,
      branchCount: branchCount ?? this.branchCount,
      organizationType: organizationType ?? this.organizationType,
      organizationId: organizationId ?? this.organizationId,
      removeLogo: removeLogo ?? this.removeLogo,
      startDate: startDate ?? this.startDate,
      socialMediaLink: socialMediaLink ?? this.socialMediaLink,
      status: status ?? this.status,
      roomCount: roomCount ?? this.roomCount,
      websiteUrl: websiteUrl ?? this.websiteUrl,
      email: email ?? this.email,
      organizationName: organizationName ?? this.organizationName,
      hotelLogo: hotelLogo ?? this.hotelLogo,
    );
  }
}
