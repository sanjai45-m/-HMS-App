import 'dart:io';

class CreateItemRequest {
  final String name;
  final int measurementId;
  final double purchaseRate;
  final String? hsnCode;
  final String itemType;
  final String? description;
  final double? gstPercentage;
  final int? minimumStockLevel;
  final int? TaxId;
  final bool withTax;
  final bool lowStockAlert;
  final double? openingStock;
  final String? asOfDate;
  final File? itemImage; // Add this field
  final String? ItemCode;

  CreateItemRequest({
    required this.name,
    required this.measurementId,
    required this.purchaseRate,
    this.hsnCode,
    required this.itemType,
    this.description,
    this.gstPercentage,
    this.minimumStockLevel,
    this.TaxId,
    required this.withTax,
    required this.lowStockAlert,
    this.openingStock,
    this.asOfDate,
    this.itemImage, // Add this parameter
    this.ItemCode,
  });

  Map<String, dynamic> toJson() {
    return {
      'Name': name,
      'MeasurementId': measurementId,
      'PurchaseRate': purchaseRate,
      'HsnCode': hsnCode ?? '',
      'ItemType': itemType,
      'Description': description ?? '',
      'Gstpercentage': gstPercentage,
      'MinimumStockLevel': minimumStockLevel,
      'TaxId': TaxId ?? '',
      'WithTax': withTax,
      'LowStockAlert': lowStockAlert,
      'OpeningStock': openingStock,
      'AsOfDate': asOfDate,
      'ItemCode': ItemCode,
    }..removeWhere((key, value) => value == null);
  }
}

class CreateItemResponse {
  final bool success;
  final String message;
  final dynamic data;

  CreateItemResponse({required this.success, required this.message, this.data});

  factory CreateItemResponse.fromJson(Map<String, dynamic> json) {
    return CreateItemResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'],
    );
  }
}
