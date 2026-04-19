class AmenityModel {
  final int amenityId;
  final String amenityName;
  final String? description;
  final String? amenityImage;
  final bool status;
  final int organizationId;
  final String organizationName;
  final String? amenityCode;
  final String? createdDate;
  final String? updatedDate;



  AmenityModel({
    required this.amenityId,
    required this.amenityName,
    this.description,
    this.amenityImage,
    required this.status,
    required this.organizationId,
    required this.organizationName,
    required this.amenityCode, this.createdDate, this.updatedDate,
  });

  factory AmenityModel.fromJson(Map<String, dynamic> json) {
    return AmenityModel(
      amenityId: json['amenityId'] ?? 0,
      amenityName: json['amenityName'] ?? '',
      description: json['description'],
      amenityImage: json['amenityImage'],
      amenityCode: json['amenityCode'],

      status: json['status'] ?? false,
      organizationId: json['organizationId'] ?? 0,
      organizationName: json['organizationName'] ?? '',
      createdDate: json['createdDate'] ?? '',
      updatedDate: json['updatedDate'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'amenityId': amenityId,
      'amenityName': amenityName,
      'description': description,
      'amenityImage': amenityImage,
      'status': status,
      'organizationId': organizationId,
      'organizationName': organizationName,
      'amenityCode': amenityCode,
      'createdDate': createdDate,
      'updatedDate': updatedDate,
    };
  }
}

class PaginationResponse {
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  PaginationResponse({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory PaginationResponse.fromJson(Map<String, dynamic> json) {
    return PaginationResponse(
      total: json['total'] ?? 0,
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 10,
      totalPages: json['totalPages'] ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total': total,
      'page': page,
      'limit': limit,
      'totalPages': totalPages,
    };
  }
}

class GetAllAmenitiesResponse {
  final List<AmenityModel> amenities;
  final PaginationResponse paginationResponse;

  GetAllAmenitiesResponse({
    required this.amenities,
    required this.paginationResponse,
  });

  factory GetAllAmenitiesResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? {};
    final userType = data['amenity'] as List<dynamic>? ?? [];

    return GetAllAmenitiesResponse(
      amenities: userType.map((item) => AmenityModel.fromJson(item)).toList(),
      paginationResponse: PaginationResponse.fromJson(
        json['paginationResponse'] ?? {},
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'amenities': amenities.map((amenity) => amenity.toJson()).toList(),
      'paginationResponse': paginationResponse.toJson(),
    };
  }
}

class AmenityFilterRequest {
  final bool? status;
  final String searchTerm;
  final String? fromDate;
  final String? toDate;
  final String orderBy;
  final String order;
  final bool getAll;

  AmenityFilterRequest({
    this.status,
    this.searchTerm = '',
    this.fromDate,
    this.toDate,
    this.orderBy = '',
    this.order = '',
    this.getAll = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'searchTerm': searchTerm,
      'fromDate': fromDate,
      'toDate': toDate,
      'orderBy': orderBy,
      'order': order,
      'getAll': getAll,
    };
  }
}

class PageRequest {
  final int page;
  final int limit;

  PageRequest({
    required this.page,
    required this.limit,
  });

  Map<String, dynamic> toJson() {
    return {
      'page': page,
      'limit': limit,
    };
  }
}

class GetAllAmenitiesRequest {
  final PageRequest pagination;
  final AmenityFilterRequest filter;

  GetAllAmenitiesRequest({required this.pagination, required this.filter});

  Map<String, dynamic> toJson() {
    return {'pagination': pagination.toJson(), 'filter': filter.toJson()};
  }
}
