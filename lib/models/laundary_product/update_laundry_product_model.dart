import 'dart:convert';

class UpdateLaundryProductRequest {
  final int productId;
  final String name;
  final List<ServiceMap> serviceMap;
  final bool status;

  UpdateLaundryProductRequest({
    required this.productId,
    required this.name,
    required this.serviceMap,
    required this.status,
  });

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'Name': name,
      'ServiceMapJson': jsonEncode(
        serviceMap.map((service) => service.toJson()).toList(),
      ),
      'status': status,
    };
  }
}

class ServiceMap {
  final int? productServiceId;
  final int serviceId;
  final double prices;

  ServiceMap({
    this.productServiceId,
    required this.serviceId,
    required this.prices,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{'ServiceId': serviceId, 'Prices': prices};

    // Only add productServiceId if it's not null
    if (productServiceId != null) {
      map['productServiceId'] = productServiceId;
    }

    return map;
  }

  factory ServiceMap.fromJson(Map<String, dynamic> json) {
    return ServiceMap(
      productServiceId: json['productServiceId'], // Keep as null if not present
      serviceId: json['ServiceId'] ?? json['serviceId'] ?? 0,
      prices: (json['Prices'] ?? json['prices'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class ServiceMapItem {
  final int serviceId;
  final double prices;
  final int? productServiceId;

  ServiceMapItem({
    required this.serviceId,
    required this.prices,
    this.productServiceId,
  });

  ServiceMap toServiceMap() {
    return ServiceMap(
      productServiceId: productServiceId, // Don't convert null to 0
      serviceId: serviceId,
      prices: prices,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productServiceId': productServiceId, // Keep it as null if it's null
      'ServiceId': serviceId,
      'Prices': prices,
    };
  }
}

class UpdateLaundryProductResponse {
  final bool status;
  final String message;

  UpdateLaundryProductResponse({required this.status, required this.message});

  factory UpdateLaundryProductResponse.fromJson(Map<String, dynamic> json) {
    return UpdateLaundryProductResponse(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
    );
  }
}
