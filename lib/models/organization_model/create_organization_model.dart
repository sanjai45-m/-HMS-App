// models/organization_model/create_organization_model.dart
import 'dart:io';

class OrganizationCreateModel {
  final int contactNo;
  final int userCount;
  final String dbName;
  final DateTime endDate;
  final int branchCount;
  final String organizationType;
  final DateTime startDate;
  final String socialMediaLink;
  final int roomCount;
  final String websiteUrl;
  final String email;
  final String organizationName;
  final File? hotelLogo;

  OrganizationCreateModel({
    required this.contactNo,
    required this.userCount,
    required this.dbName,
    required this.endDate,
    required this.branchCount,
    required this.organizationType,
    required this.startDate,
    required this.socialMediaLink,
    required this.roomCount,
    required this.websiteUrl,
    required this.email,
    required this.organizationName,
    this.hotelLogo,
  });

  // Fix the fromJson method to handle null values
  factory OrganizationCreateModel.fromJson(Map<String, dynamic> json) {
    return OrganizationCreateModel(
      contactNo: json['ContactNo'] != null
          ? int.tryParse(json['ContactNo'].toString()) ?? 0
          : 0,
      userCount: json['UserCount'] != null
          ? int.tryParse(json['UserCount'].toString()) ?? 0
          : 0,
      dbName: json['DbName']?.toString() ?? '',
      endDate: json['EndDate'] != null
          ? DateTime.parse(json['EndDate'].toString())
          : DateTime.now(),
      branchCount: json['BranchCount'] != null
          ? int.tryParse(json['BranchCount'].toString()) ?? 0
          : 0,
      organizationType: json['OrganizationType']?.toString() ?? '',
      startDate: json['StartDate'] != null
          ? DateTime.parse(json['StartDate'].toString())
          : DateTime.now(),
      socialMediaLink: json['SocialMediaLink']?.toString() ?? '',
      roomCount: json['RoomCount'] != null
          ? int.tryParse(json['RoomCount'].toString()) ?? 0
          : 0,
      websiteUrl: json['Websiteurl']?.toString() ?? '',
      email: json['Email']?.toString() ?? '',
      organizationName: json['OrganizationName']?.toString() ?? '',
      hotelLogo: null, // Files typically not in JSON responses
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ContactNo': contactNo,
      'UserCount': userCount,
      'DbName': dbName,
      'EndDate': endDate.toIso8601String(),
      'BranchCount': branchCount,
      'OrganizationType': organizationType,
      'StartDate': startDate.toIso8601String(),
      'SocialMediaLink': socialMediaLink,
      'RoomCount': roomCount,
      'Websiteurl': websiteUrl,
      'Email': email,
      'OrganizationName': organizationName,
    };
  }
}
