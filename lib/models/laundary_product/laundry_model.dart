import 'dart:convert';
import 'dart:io';

class LaundryProduct {
  final String name;
  final File? image;
  final List<ServiceMap> serviceMaps;

  LaundryProduct({
    required this.name,
    required this.image,
    required this.serviceMaps,
  });

  Map<String, dynamic> toJson() {
    return {
      'Name': name,
      'ServiceeMapJson': jsonEncode(serviceMaps.map((map) => map.toJson()).toList()),
    };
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

  Map<String, dynamic> toJson() {
    return {
      'serviceId': serviceId,
      'prices': prices,
    };
  }
}

class LaundryResponse {
  final bool status;
  final String message;

  LaundryResponse({
    required this.status,
    required this.message,
  });

  factory LaundryResponse.fromJson(Map<String, dynamic> json) {
    return LaundryResponse(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
    );
  }
}