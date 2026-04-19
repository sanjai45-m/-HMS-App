import 'package:hms_backoffice/models/organization_model/organization_response_model.dart';
import 'package:hms_backoffice/models/organization_model/total_records_model.dart';

class OrganizationListResponse {
  final List<OrganizationResponse> organizations;
  final TotalRecords totalRecords;

  OrganizationListResponse({
    required this.organizations,
    required this.totalRecords,
  });

  factory OrganizationListResponse.fromJson(Map<String, dynamic> json) {
    return OrganizationListResponse(
      organizations: (json['organization'] as List)
          .map((item) => OrganizationResponse.fromJson(item))
          .toList(),
      totalRecords: TotalRecords.fromJson(json['totalRecords']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'organization': organizations.map((org) => org.toJson()).toList(),
      'totalRecords': totalRecords.toJson(),
    };
  }

  // Helper methods
  int get totalCount => totalRecords.total;
  int get currentPage => totalRecords.page;
  int get itemsPerPage => totalRecords.limit;
  bool get hasNextPage => totalRecords.hasNextPage;
  bool get hasPreviousPage => totalRecords.hasPreviousPage;
}
