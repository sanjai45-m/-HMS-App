class GetLaundryProductResponse {
  final bool status;
  final String message;
  final List<LaundryProduct> data;
  final PaginationInfo pagination;

  GetLaundryProductResponse({
    required this.status,
    required this.message,
    required this.data,
    required this.pagination,
  });

  factory GetLaundryProductResponse.fromJson(Map<String, dynamic> json) {
    return GetLaundryProductResponse(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
      data: (json['data'] as List<dynamic>?)
          ?.map((item) => LaundryProduct.fromJson(item))
          .toList() ?? [],
      pagination: PaginationInfo.fromJson(json['pagination']),
    );
  }
}

class LaundryProduct {
  final int laundryProductId;
  final String name;
  final String? imageUrl;
  final bool status;
  final DateTime createdDate;
  final DateTime? updateDate;
  final List<ServiceMap> serviceMaps;

  LaundryProduct({
    required this.laundryProductId,
    required this.name,
    this.imageUrl,
    required this.status,
    required this.createdDate,
    this.updateDate,
    required this.serviceMaps,
  });

  factory LaundryProduct.fromJson(Map<String, dynamic> json) {
    return LaundryProduct(
      laundryProductId: json['laundryProductId'] ?? 0,
      name: json['name'] ?? '',
      imageUrl: json['imageUrl'],
      status: json['status'] ?? false,
      createdDate: DateTime.parse(json['createdDate']),
      updateDate: json['updateDate'] != null
          ? DateTime.parse(json['updateDate'])
          : null,
      serviceMaps: (json['serviceMaps'] as List<dynamic>?)
          ?.map((item) => ServiceMap.fromJson(item))
          .toList() ?? [],
    );
  }

  List<String> get serviceNames {
    return serviceMaps.map((service) {
      switch (service.serviceId) {
        case 1: return "Wash";
        case 2: return "Iron";
        case 3: return "Dry Clean";
        default: return "Service ${service.serviceId}";
      }
    }).toList();
  }
  String get formattedCreatedDate {
    return '${createdDate.day} ${_getMonthName(createdDate.month)} ${createdDate.year}';
  }

  String _getMonthName(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[month - 1];
  }
}

class ServiceMap {
  final int productServiceId;
  final int serviceId;
  final double prices;

  ServiceMap({
    required this.productServiceId,
    required this.serviceId,
    required this.prices,
  });

  factory ServiceMap.fromJson(Map<String, dynamic> json) {
    return ServiceMap(
      productServiceId: json['productServiceId'] ?? 0,
      serviceId: json['serviceId'] ?? 0,
      prices: (json['prices'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class PaginationInfo {
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  PaginationInfo({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory PaginationInfo.fromJson(Map<String, dynamic> json) {
    return PaginationInfo(
      total: json['total'] ?? 0,
      page: json['page'] ?? 0,
      limit: json['limit'] ?? 0,
      totalPages: json['totalPages'] ?? 0,
    );
  }
}

// Request models
class LaundryProductRequest {
  final PaginationRequest pagination;
  final FilterRequest filter;

  LaundryProductRequest({
    required this.pagination,
    required this.filter,
  });

  Map<String, dynamic> toJson() {
    return {
      'pagination': pagination.toJson(),
      'filter': filter.toJson(),
    };
  }
}

class PaginationRequest {
  final int page;
  final int limit;

  PaginationRequest({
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

class FilterRequest {
  final bool? status;
  final String? searchTerm;
  final String? fromDate;
  final String? toDate;
  final String? orderBy;
  final String? order;
  final bool getAll;

  FilterRequest({
    this.status,
    this.searchTerm,
    this.fromDate,
    this.toDate,
    this.orderBy,
    this.order,
    this.getAll = false,
  });

  Map<String, dynamic> toJson() {
    return {
      if (status != null) 'status': status,
      if (searchTerm != null) 'searchTerm': searchTerm,
      if (fromDate != null) 'fromDate': fromDate,
      if (toDate != null) 'toDate': toDate,
      if (orderBy != null) 'orderBy': orderBy,
      if (order != null) 'order': order,
      'getAll': getAll,
    };
  }
}