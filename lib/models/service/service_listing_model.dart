
class ServiceListingRequest {
  final ServicePaginationRequest pagination;
  final ServiceFilterRequest filter;

  ServiceListingRequest({required this.pagination, required this.filter});

  Map<String, dynamic> toJson() {
    return {'pagination': pagination.toJson(), 'filter': filter.toJson()};
  }
}

class ServicePaginationRequest {
  final int page;
  final int limit;

  ServicePaginationRequest({required this.page, required this.limit});

  Map<String, dynamic> toJson() {
    return {'page': page, 'limit': limit};
  }
}

class ServiceFilterRequest {
  final bool? status;
  final bool getAll;
  final bool isFreeService;
  final String? search;
  final int? serviceCategoryId;
  final String? orderBy;
  final String? order;
  final String? fromDate;
  final String? toDate;

  ServiceFilterRequest({
    this.status,
    required this.getAll,
    required this.isFreeService,
    this.search,
    this.serviceCategoryId,
    this.orderBy,
    this.order,
    this.fromDate,
    this.toDate,
  });

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'getAll': getAll,
      'isFreeService': isFreeService,
      'search': search,
      'serviceCategoryId': serviceCategoryId,
      'orderBy': orderBy,
      'order': order,
      'fromDate': fromDate,
      'toDate': toDate,
    }..removeWhere((key, value) => value == null);
  }
}

class ServiceListingResponse {
  final List<ServiceItemModel> services;
  final PaginationInfo? paginationResponse;

  ServiceListingResponse({required this.services, this.paginationResponse});

  factory ServiceListingResponse.fromJson(Map<String, dynamic> json) {
    return ServiceListingResponse(
      services:
          (json['services'] as List<dynamic>?)
              ?.map((item) => ServiceItemModel.fromJson(item))
              .toList() ??
          [],
      paginationResponse: json['pagination'] != null
          ? PaginationInfo.fromJson(json['pagination'])
          : null,
    );
  }
}

class ServiceItemModel {
  final int id;
  final String name;
  final String description;
  final double rate;
  final bool status;
  final int serviceCategoryId;
  final String serviceCategoryName;
  final DateTime createdDate;
  final bool isFreeService;
  final DateTime? updatedDate;

  ServiceItemModel({
    required this.id,
    required this.name,
    required this.description,
    required this.rate,
    required this.status,
    required this.serviceCategoryId,
    required this.serviceCategoryName,
    required this.createdDate,
    required this.isFreeService,
    this.updatedDate,
  });

  factory ServiceItemModel.fromJson(Map<String, dynamic> json) {
    return ServiceItemModel(
      id: json['serviceId'] ?? 0,
      name: json['serviceName'] ?? '',
      description: json['description'] ?? '',
      rate: (json['serviceCost'] ?? 0.0)
          .toDouble(), // Using serviceCost instead of rate
      status: json['status'] ?? false,
      serviceCategoryId: json['serviceCategoryId'] ?? 0,
      serviceCategoryName: json['serviceCategoryName'] ?? '',
      createdDate: DateTime.parse(
        json['createdDate'] ?? DateTime.now().toIso8601String(),
      ),
      isFreeService: json['isFreeService'] ?? false,
      updatedDate: json['updatedDate'] != null
          ? DateTime.parse(json['updatedDate'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'rate': rate,
      'status': status,
      'serviceCategoryId': serviceCategoryId,
      'serviceCategoryName': serviceCategoryName,
      'createdDate': createdDate.toIso8601String(),
      'isFreeService': isFreeService,
      'updatedDate': updatedDate?.toIso8601String(),
    };
  }
}

class PaginationInfo {
  final int page;
  final int limit;
  final int total;
  final int totalPages;

  PaginationInfo({
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  factory PaginationInfo.fromJson(Map<String, dynamic> json) {
    return PaginationInfo(
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 10,
      total: json['total'] ?? 0,
      totalPages: json['totalPages'] ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'page': page,
      'limit': limit,
      'total': total,
      'totalPages': totalPages,
    };
  }
}
