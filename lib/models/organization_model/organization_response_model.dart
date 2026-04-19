import 'package:flutter/material.dart';
import 'package:hms_backoffice/models/organization_model/total_records_model.dart';
import 'package:hms_backoffice/models/organization_model/update_organization_model.dart';
import 'package:intl/intl.dart';

class MainOrganizationListResponse {
  final List<OrganizationResponse> organizations;
  final TotalRecords totalRecords;

  MainOrganizationListResponse({
    required this.organizations,
    required this.totalRecords,
  });

  factory MainOrganizationListResponse.fromJson(Map<String, dynamic> json) {
    final list = json['organization'];

    return MainOrganizationListResponse(
      organizations: list is List
          ? list.map((e) => OrganizationResponse.fromJson(e)).toList() : [],
      totalRecords: TotalRecords.fromJson(json['totalRecords']),
    );
  }
}


class OrganizationResponse {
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
  final DateTime createdDate;
  final DateTime? updatedDate;
  final bool status;

  OrganizationResponse({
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
    required this.createdDate,
    this.updatedDate,
    required this.status,
  });

  factory OrganizationResponse.fromJson(Map<String, dynamic> json) {
    return OrganizationResponse(
      organizationId: json['organizationId'] ?? 0,
      organizationName: json['organizationName'] ?? '',
      organizationType: json['organizationType'] ?? '',
      startDate: DateTime.parse(json['startDate']),
      endDate: DateTime.parse(json['endDate']),
      branchCount: json['branchCount'] ?? 0,
      userCount: json['userCount'] ?? 0,
      roomCount: json['roomCount'] ?? 0,
      websiteurl: json['websiteurl'],
      contactNo: (json['contactNo'] is int) ? json['contactNo'] : null,
      email: json['email'],
      socialMediaLink: json['socialMediaLink'],
      hotelLogo: json['hotelLogo'],
      createdDate: DateTime.parse(json['createdDate']),
      updatedDate: json['updatedDate'] != null
          ? DateTime.parse(json['updatedDate'])
          : null,
      status: json['status'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'organizationId': organizationId,
      'organizationName': organizationName,
      'organizationType': organizationType,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'branchCount': branchCount,
      'userCount': userCount,
      'roomCount': roomCount,
      if (websiteurl != null) 'websiteurl': websiteurl,
      if (contactNo != null) 'contactNo': contactNo,
      if (email != null) 'email': email,
      if (socialMediaLink != null) 'socialMediaLink': socialMediaLink,
      if (hotelLogo != null) 'hotelLogo': hotelLogo,
      'createdDate': createdDate.toIso8601String(),
      if (updatedDate != null) 'updatedDate': updatedDate!.toIso8601String(),
      'status': status,
    };
  }

  UpdateOrganizationModel toUpdateModel() {
    return UpdateOrganizationModel(
      contactNo: contactNo ?? 0,
      userCount: userCount,
      endDate: endDate,
      branchCount: branchCount,
      organizationType: organizationType,
      organizationId: organizationId,
      removeLogo: false,
      startDate: startDate,
      socialMediaLink: socialMediaLink ?? '',
      status: status,
      roomCount: roomCount,
      websiteUrl: websiteurl ?? '',
      email: email ?? '',
      organizationName: organizationName,
      hotelLogo: null,
    );
  }

  // Helper methods
  String get formattedStartDate {
    return DateFormat('dd MMM yyyy').format(startDate);
  }

  String get formattedEndDate {
    return DateFormat('dd MMM yyyy').format(endDate);
  }

  String get formattedCreatedDate {
    return DateFormat('dd MMM yyyy').format(createdDate);
  }

  String get formattedUpdatedDate {
    return updatedDate != null
        ? DateFormat('dd MMM yyyy').format(updatedDate!)
        : 'Never';
  }

  bool get isActive => status == true;

  String get statusText => isActive ? 'Active' : 'Inactive';

  Color get statusColor => isActive ? Colors.green : Colors.red;

  // Copy with method
  OrganizationResponse copyWith({
    int? organizationId,
    String? organizationName,
    String? organizationType,
    DateTime? startDate,
    DateTime? endDate,
    int? branchCount,
    int? userCount,
    int? roomCount,
    String? websiteurl,
    int? contactNo,
    String? email,
    String? socialMediaLink,
    String? hotelLogo,
    DateTime? createdDate,
    DateTime? updatedDate,
    bool? status,
  }) {
    return OrganizationResponse(
      organizationId: organizationId ?? this.organizationId,
      organizationName: organizationName ?? this.organizationName,
      organizationType: organizationType ?? this.organizationType,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      branchCount: branchCount ?? this.branchCount,
      userCount: userCount ?? this.userCount,
      roomCount: roomCount ?? this.roomCount,
      websiteurl: websiteurl ?? this.websiteurl,
      contactNo: contactNo ?? this.contactNo,
      email: email ?? this.email,
      socialMediaLink: socialMediaLink ?? this.socialMediaLink,
      hotelLogo: hotelLogo ?? this.hotelLogo,
      createdDate: createdDate ?? this.createdDate,
      updatedDate: updatedDate ?? this.updatedDate,
      status: status ?? this.status,
    );
  }
}
