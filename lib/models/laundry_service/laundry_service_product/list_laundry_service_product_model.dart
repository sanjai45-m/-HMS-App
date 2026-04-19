class LaundryProductPaginationRequest {
  final int page;
  final int limit;
  final bool? status;
  final int? laundryProductId;
  final String? searchTerm;
  final String? orderBy;
  final String? order;
  final bool? getAll;

  LaundryProductPaginationRequest({
    required this.page,
    required this.limit,
    this.status,
    this.laundryProductId,
    this.searchTerm,
    this.orderBy,
    this.order,
    this.getAll,
  });

  Map<String, dynamic> toJson() {
    final filter = <String, dynamic>{};

    if (status != null) filter["status"] = status;
    if (laundryProductId != null) {
      filter["laundryProductId"] = laundryProductId;
    }
    if (searchTerm != null && searchTerm!.isNotEmpty) {
      filter["searchTerm"] = searchTerm;
    }
    if (orderBy != null) filter["orderBy"] = orderBy;
    if (order != null) filter["order"] = order;
    if (getAll != null) filter["getAll"] = getAll;

    return {
      "filter": filter,
      "pagination": {
        "page": page,
        "limit": limit,
      }
    };
  }
}


class LaundryProductPaginationResponse {
  final String message;
  final List<LaundryProductItem> laundryProducts;
  final LaundryProductPagination pagination;

  LaundryProductPaginationResponse({
    required this.message,
    required this.laundryProducts,
    required this.pagination,
  });

  factory LaundryProductPaginationResponse.fromJson(
      Map<String, dynamic> json) {
    return LaundryProductPaginationResponse(
      message: json["message"] ?? "",
      laundryProducts: (json["laundryProducts"] as List)
          .map((e) => LaundryProductItem.fromJson(e))
          .toList(),
      pagination:
      LaundryProductPagination.fromJson(json["pagination"]),
    );
  }
}


class LaundryProductItem {
  final int laundryProductId;
  final String productName;
  final String description;
  final double laundryPrice;
  final bool status;
  final DateTime createdDate;
  final DateTime? updatedDate;

  LaundryProductItem({
    required this.laundryProductId,
    required this.productName,
    required this.description,
    required this.laundryPrice,
    required this.status,
    required this.createdDate,
    this.updatedDate,
  });

  factory LaundryProductItem.fromJson(Map<String, dynamic> json) {
    return LaundryProductItem(
      laundryProductId: json["laundryProductId"],
      productName: json["productName"],
      description: json["description"],
      laundryPrice: (json["laundryPrice"] as num).toDouble(),
      status: json["status"],
      createdDate: DateTime.parse(json["createdDate"]),
      updatedDate: json["updatedDate"] == null
          ? null
          : DateTime.parse(json["updatedDate"]),
    );
  }
}

class LaundryProductPagination {
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  LaundryProductPagination({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory LaundryProductPagination.fromJson(Map<String, dynamic> json) {
    return LaundryProductPagination(
      total: json['total'] ?? 0,
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 20,
      totalPages: json['totalPages'] ?? 1,
    );
  }
}
