class GetServiceModel {
  final ServiceData data;

  GetServiceModel({required this.data});

  factory GetServiceModel.fromJson(Map<String, dynamic> json) {
    return GetServiceModel(data: ServiceData.fromJson(json['data'] ?? {}));
  }

  Map<String, dynamic> toJson() {
    return {'data': data.toJson()};
  }
}

class ServiceData {
  final List<ServiceModel> services;
  final ServicePagination pagination;

  ServiceData({required this.services, required this.pagination});

  factory ServiceData.fromJson(Map<String, dynamic> json) {
    List<ServiceModel> services = [];
    if (json['services'] != null) {
      var servicesList = json['services'] as List;
      services = servicesList
          .map((serviceJson) => ServiceModel.fromJson(serviceJson))
          .toList();
    }

    return ServiceData(
      services: services,
      pagination: ServicePagination.fromJson(json['pagination'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'services': services.map((service) => service.toJson()).toList(),
      'pagination': pagination.toJson(),
    };
  }
}

class ServiceModel {
  final int serviceId;
  final String serviceName;
  final String? code;
  final int serviceCategoryId;
  final String serviceCategoryName;
  final bool isFreeService;
  final String description;
  final List<TaxModel> tax;
  final double serviceCost;
  final double totalPrice;
  final bool status;
  final DateTime createdDate;
  final DateTime? updatedDate;

  ServiceModel({
    required this.serviceId,
    required this.serviceName,
    this.code,
    required this.serviceCategoryId,
    required this.serviceCategoryName,
    required this.isFreeService,
    required this.description,
    required this.tax,
    required this.serviceCost,
    required this.totalPrice,
    required this.status,
    required this.createdDate,
    this.updatedDate,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    var taxList = json['tax'] as List? ?? [];
    List<TaxModel> taxes = taxList
        .map((taxJson) => TaxModel.fromJson(taxJson))
        .toList();

    return ServiceModel(
      serviceId: json['serviceId'] ?? 0,
      serviceName: json['serviceName'] ?? '',
      code: json['code'],
      serviceCategoryId: json['serviceCategoryId'] ?? 0,
      serviceCategoryName: json['serviceCategoryName'] ?? '',
      isFreeService: json['isFreeService'] ?? false,
      description: json['description'] ?? '',
      tax: taxes,
      serviceCost: (json['serviceCost'] ?? 0.0).toDouble(),
      totalPrice: (json['totalPrice'] ?? 0.0).toDouble(),
      status: json['status'] ?? false,
      createdDate: DateTime.parse(
        json['createdDate'] ?? DateTime.now().toIso8601String(),
      ),
      updatedDate: json['updatedDate'] != null
          ? DateTime.parse(json['updatedDate'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'serviceId': serviceId,
      'serviceName': serviceName,
      'code': code,
      'serviceCategoryId': serviceCategoryId,
      'serviceCategoryName': serviceCategoryName,
      'isFreeService': isFreeService,
      'description': description,
      'tax': tax.map((tax) => tax.toJson()).toList(),
      'serviceCost': serviceCost,
      'totalPrice': totalPrice,
      'status': status,
      'createdDate': createdDate.toIso8601String(),
      'updatedDate': updatedDate?.toIso8601String(),
    };
  }

  // Helper methods
  double get totalTaxPercentage {
    return tax.fold(0.0, (sum, tax) => sum + tax.taxPercentage);
  }

  double get taxAmount {
    return totalPrice - serviceCost;
  }

  String get taxInfo {
    if (tax.isEmpty) return 'No tax';
    return tax.map((t) => '${t.taxName} (${t.taxPercentage}%)').join(', ');
  }

  String get formattedPrice => '₹${totalPrice.toStringAsFixed(2)}';
  String get formattedTotalPrice => '₹${serviceCost.toStringAsFixed(2)}';
  String get statusText => status ? "Active" : "Inactive";
}

class TaxModel {
  final int taxId;
  final String taxName;
  final double taxPercentage;

  TaxModel({
    required this.taxId,
    required this.taxName,
    required this.taxPercentage,
  });

  factory TaxModel.fromJson(Map<String, dynamic> json) {
    return TaxModel(
      taxId: json['taxId'] ?? 0,
      taxName: json['taxName'] ?? '',
      taxPercentage: (json['taxPercentage'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'taxId': taxId, 'taxName': taxName, 'taxPercentage': taxPercentage};
  }
}

class ServicePagination {
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  ServicePagination({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory ServicePagination.fromJson(Map<String, dynamic> json) {
    return ServicePagination(
      total: json['total'] ?? 0,
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 20,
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
