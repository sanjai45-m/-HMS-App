import 'dart:io';

class UpdateItemRequest {
  final String itemId;
  final String name;
  final int measurementId;
  final bool DeleteImage;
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
  final File? itemImage;
  final bool Status;

  UpdateItemRequest({
    required this.itemId,
    required this.name,
    required this.measurementId,
    this.DeleteImage = false,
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
    this.itemImage,
    required this.Status,
  });

  Map<String, dynamic> toJson() {
    return {
      'Name': name,
      'MeasurementId': measurementId,
      'DeleteImage': DeleteImage,
      'PurchaseRate': purchaseRate,
      'HsnCode': hsnCode ?? '',
      'ItemType': itemType,
      'Description': description ?? '',
      'Gstpercentage': gstPercentage,
      'MinimumStockLevel': minimumStockLevel,
      'TaxId': TaxId,
      'WithTax': withTax,
      'LowStockAlert': lowStockAlert,
      'OpeningStock': openingStock,
      'AsOfDate': asOfDate ?? '',
      'Status': Status,
    }..removeWhere((key, value) => value == null);
  }
}

class UpdateItemResponse {
  final bool success;
  final String message;
  final dynamic data;

  UpdateItemResponse({required this.success, required this.message, this.data});

  factory UpdateItemResponse.fromJson(Map<String, dynamic> json) {
    return UpdateItemResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'],
    );
  }
}
