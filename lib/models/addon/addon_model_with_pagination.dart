class AddOnModel {
  final int addOnId;
  final String addOnName;
  final String? description;
  final int branchId;
  final String branchName;
  final double price;
  final bool status;
  final double totalPrice;
  final List<AddOnTax> tax;
  final String createdDate;
  final String? updatedDate;
  final List<MappedAddon> mappedAddons;

  AddOnModel({
    required this.addOnId,
    required this.addOnName,
    this.description,
    required this.branchId,
    required this.branchName,
    required this.price,
    required this.status,
    required this.totalPrice,
    required this.tax,
    required this.createdDate,
    this.updatedDate,
    required this.mappedAddons,
  });

  factory AddOnModel.fromJson(Map<String, dynamic> json) {
    return AddOnModel(
      addOnId: json['addOnId'] ?? 0,
      addOnName: json['addOnName'] ?? '',
      description: json['description'],
      branchId: json['branchId'] ?? 0,
      branchName: json['branchName'] ?? '',
      price: (json['price'] ?? 0.0).toDouble(),
      status: json['status'] ?? false,
      totalPrice: (json['totalPrice'] ?? 0.0).toDouble(),
      tax:
          (json['tax'] as List<dynamic>?)
              ?.map((item) => AddOnTax.fromJson(item))
              .toList() ??
          [],
      createdDate: json['createdDate'] ?? '',
      updatedDate: json['updatedDate'],
      mappedAddons:
          (json['mappedAddons'] as List<dynamic>?)
              ?.map((item) => MappedAddon.fromJson(item))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'addOnId': addOnId,
      'addOnName': addOnName,
      'description': description,
      'branchId': branchId,
      'branchName': branchName,
      'price': price,
      'status': status,
      'totalPrice': totalPrice,
      'tax': tax.map((item) => item.toJson()).toList(),
      'createdDate': createdDate,
      'updatedDate': updatedDate,
      'mappedAddons': mappedAddons.map((item) => item.toJson()).toList(),
    };
  }

  // Helper method to get display price
  String get displayPrice => '₹${price.toStringAsFixed(0)}';

  // Helper method to get display name with price
  String get displayName => '$addOnName ($displayPrice)';
}

class AddOnTax {
  final int taxId;
  final String taxName;
  final double taxPercentage;

  AddOnTax({
    required this.taxId,
    required this.taxName,
    required this.taxPercentage,
  });

  factory AddOnTax.fromJson(Map<String, dynamic> json) {
    return AddOnTax(
      taxId: json['taxId'] ?? 0,
      taxName: json['taxName'] ?? '',
      taxPercentage: (json['taxPercentage'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'taxId': taxId, 'taxName': taxName, 'taxPercentage': taxPercentage};
  }
}

class MappedAddon {
  final String title;
  final List<String> names;

  MappedAddon({required this.title, required this.names});

  factory MappedAddon.fromJson(Map<String, dynamic> json) {
    return MappedAddon(
      title: json['title'] ?? '',
      names:
          (json['names'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {'title': title, 'names': names};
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

class GetAllAddOnsResponse {
  final List<AddOnModel> addOns;
  final PaginationResponse paginationResponse;

  GetAllAddOnsResponse({
    required this.addOns,
    required this.paginationResponse,
  });

  factory GetAllAddOnsResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? {};
    final addOnList = data['addOn'] as List<dynamic>? ?? [];
    final paginationData = data['pagination'] as Map<String, dynamic>? ?? {};

    return GetAllAddOnsResponse(
      addOns: addOnList.map((item) => AddOnModel.fromJson(item)).toList(),
      paginationResponse: PaginationResponse.fromJson(paginationData),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'addOns': addOns.map((addOn) => addOn.toJson()).toList(),
      'paginationResponse': paginationResponse.toJson(),
    };
  }
}

class AddOnFilterRequest {
  final int? branchId;
  final bool getAll;
  final String search;
  final String orderBy;
  final String order;
  final bool? status;

  AddOnFilterRequest({
    this.branchId,
    this.getAll = false,
    this.search = '',
    this.orderBy = '',
    this.order = '',
    this.status,
  });

  Map<String, dynamic> toJson() {
    return {
      'branchId': branchId,
      'getAll': getAll,
      'search': search,
      'orderBy': orderBy,
      'order': order,
      'status': status,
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

class GetAllAddOnsRequest {
  final PageRequest pagination;
  final AddOnFilterRequest filter;

  GetAllAddOnsRequest({required this.pagination, required this.filter});

  Map<String, dynamic> toJson() {
    return {'pagination': pagination.toJson(), 'filter': filter.toJson()};
  }
}
