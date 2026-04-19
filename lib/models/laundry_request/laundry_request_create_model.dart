import 'dart:convert';

class LaundryRequestCreateRequest {
  final DateTime date;
  final DateTime? exceptedDeliveryDate;
  final int bookingRoomMapId;
  final int roomId;
  final int branchId;
  final String roomNo;
  final String guestName;
  final int contactNo;
  final String? remarks;
  final double subTotal;
  final List<LaundryProductDetail> laundryProductDetails;
  final List<LaundryTaxDetail> laundryTaxDetails;
  final double grandTotal;

  LaundryRequestCreateRequest({
    required this.date,
    this.exceptedDeliveryDate,
    required this.bookingRoomMapId,
    required this.roomId,
    required this.roomNo,
    required this.guestName,
    required this.contactNo,
    this.remarks,
    required this.subTotal,
    required this.laundryProductDetails,
    required this.laundryTaxDetails,
    required this.grandTotal, required this.branchId,
  });

  Map<String, dynamic> toJson() => {
    "date": date.toIso8601String(),
    "exceptedDeliveryDate": exceptedDeliveryDate?.toIso8601String(),
    "bookingRoomMapId": bookingRoomMapId,
    "roomId": roomId,
    "branchId": branchId,
    "roomNo": roomNo,
    "guestName": guestName,
    "contactNo": contactNo,
    "remarks": remarks,
    "subTotal": subTotal,
    "laundryProductDetails": laundryProductDetails
        .map((x) => x.toJson())
        .toList(),
    "laundryTaxDetails": laundryTaxDetails.map((x) => x.toJson()).toList(),
    "grandTotal": grandTotal,
  };

  String toJsonString() => json.encode(toJson());
}

class LaundryProductDetail {
  final int? laundryRequestProductId;
  final int productId;
  final int serviceId;
  final double basePrice;
  final int quantity;

  LaundryProductDetail({
    required this.laundryRequestProductId,
    required this.productId,
    required this.serviceId,
    required this.basePrice,
    required this.quantity,
  });

  Map<String, dynamic> toJson() => {
    "laundryRequestProductId": laundryRequestProductId,
    "productId": productId,
    "serviceId": serviceId,
    "basePrice": basePrice,
    "quantity": quantity,

  };
}

class LaundryTaxDetail {
  final int laundryRequestTaxId;
  final int taxId;
  final double taxPercentage;
  final String taxType;
  final double taxAmount;

  LaundryTaxDetail({
    required this.laundryRequestTaxId,
    required this.taxId,
    required this.taxPercentage,
    required this.taxType,
    required this.taxAmount,
  });

  Map<String, dynamic> toJson() => {
    "laundryRequestTaxId": laundryRequestTaxId,
    "taxId": taxId,
    "taxPercentage": taxPercentage,
    "taxType": taxType,
    "taxAmount": taxAmount,
  };
}
//
class LaundryRequestCreateResponse {
  final bool isSuccess;
  final String message;
  final int laundryRequestId;

  LaundryRequestCreateResponse({
    required this.isSuccess,
    required this.message,
    required this.laundryRequestId,
  });

  factory LaundryRequestCreateResponse.fromJson(Map<String, dynamic> json) =>
      LaundryRequestCreateResponse(
        isSuccess: json["isSuccess"] ?? false,
        message: json["message"] ?? "",
        laundryRequestId: json["laundryRequestId"] ?? 0,
      );
}
