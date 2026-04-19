
class TaxModel {
  final int taxId;
  final String taxName;
  final String? description;
  final double percentage;
  final bool status;
  final int branchId;
  final String branchName;
  final String createdDate;
  final String? updatedDate;
  final List<MappedTax> mappedTaxes;

  TaxModel({
    required this.taxId,
    required this.taxName,
    this.description,
    required this.percentage,
    required this.status,
    required this.branchId,
    required this.branchName,
    required this.createdDate,
    this.updatedDate,
    required this.mappedTaxes,
  });

  factory TaxModel.fromJson(Map<String, dynamic> json) {
    return TaxModel(
      taxId: json['taxId'] ?? 0,
      taxName: json['taxName'] ?? '',
      description: json['description'],
      percentage: (json['percentage'] ?? 0.0).toDouble(),
      status: json['status'] ?? false,
      branchId: json['branchId'] ?? 0,
      branchName: json['branchName'] ?? '',
      createdDate: json['createdDate'] ?? '',
      updatedDate: json['updatedDate'],
      mappedTaxes:
      (json['mappedTaxes'] as List<dynamic>?)
          ?.map((item) => MappedTax.fromJson(item))
          .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'taxId': taxId,
      'taxName': taxName,
      'description': description,
      'percentage': percentage,
      'status': status,
      'branchId': branchId,
      'branchName': branchName,
      'createdDate': createdDate,
      'updatedDate': updatedDate,
      'mappedTaxes': mappedTaxes.map((item) => item.toJson()).toList(),
    };
  }

  String get displayName => '$taxName (${percentage.toStringAsFixed(1)}%)';
}

class MappedTax {
  final String title;
  final List<String> names;

  MappedTax({required this.title, required this.names});

  factory MappedTax.fromJson(Map<String, dynamic> json) {
    return MappedTax(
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

class GetAllTaxesResponse {
  final List<TaxModel> taxes;
  final PaginationResponse paginationResponse;

  GetAllTaxesResponse({required this.taxes, required this.paginationResponse});

  factory GetAllTaxesResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? {};
    final taxList = data['tax'] as List<dynamic>? ?? [];
    final paginationData = data['pagination'] as Map<String, dynamic>? ?? {};

    return GetAllTaxesResponse(
      taxes: taxList.map((item) => TaxModel.fromJson(item)).toList(),
      paginationResponse: PaginationResponse.fromJson(paginationData),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'taxes': taxes.map((tax) => tax.toJson()).toList(),
      'paginationResponse': paginationResponse.toJson(),
    };
  }
}

class TaxFilterRequest {
  final int? branchId;
  final bool? status;
  final String searchTerm;
  final String? fromDate;
  final String? toDate;
  final String orderBy;
  final String order;
  final bool getAll;

  TaxFilterRequest({
    this.branchId,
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
      'branchId': branchId,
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

class GetAllTaxesRequest {
  final PageRequest paginationRequest;
  final TaxFilterRequest taxfilter;

  GetAllTaxesRequest({
    required this.paginationRequest,
    required this.taxfilter,
  });

  Map<String, dynamic> toJson() {
    return {
      'paginationRequest': paginationRequest.toJson(),
      'taxfilter': taxfilter.toJson(),
    };
  }
}