import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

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
  final DateTime createdDate;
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
    required this.createdDate,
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
      'websiteurl': websiteurl,
      'contactNo': contactNo,
      'email': email,
      'socialMediaLink': socialMediaLink,
      'hotelLogo': hotelLogo,
      'createdDate': createdDate.toIso8601String(),
      'updatedDate': updatedDate?.toIso8601String(),
      'status': status,
    };
  }

  // Convert to your existing model format for UI compatibility
  Map<String, String> toMap() {
    return {
      'name': organizationName,
      'type': organizationType,
      'image': hotelLogo ?? '',
      'status': status ? 'Active' : 'Inactive',
      'createdDate': DateFormat('dd MMM yyyy').format(createdDate),
      'dateKey': DateFormat('dd MMM yyyy').format(createdDate),
    };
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

  String get statusText => status ? 'Active' : 'Inactive';

  Color get statusColor =>
      status ? const Color(0xFF1FA155) : const Color(0xFFD32F2F);
}
