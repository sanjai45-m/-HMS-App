// models/laundry_request/laundry_request_update_model.dart
import 'dart:convert';

import 'laundry_request_create_model.dart';

class LaundryRequestUpdateRequest {
  final DateTime date;
  final DateTime? exceptedDeliveryDate;
  final int bookingRoomMapId;
  final int roomId;
  final String roomNo;
  final String guestName;
  final int contactNo;
  final String? remarks;
  final double subTotal;
  final List<LaundryProductDetail> laundryProductDetails;
  final List<LaundryTaxDetail> laundryTaxDetails;
  final double grandTotal;
  final int laundryRequestId;
  final List<int>? productIdsToDelete;

  LaundryRequestUpdateRequest({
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
    required this.grandTotal,
    required this.laundryRequestId,
    this.productIdsToDelete,
  });

  Map<String, dynamic> toJson() => {
    "date": date.toIso8601String(),
    "exceptedDeliveryDate": exceptedDeliveryDate?.toIso8601String(),
    "bookingRoomMapId": bookingRoomMapId,
    "roomId": roomId,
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
    "laundryRequestId": laundryRequestId,
    if (productIdsToDelete != null && productIdsToDelete!.isNotEmpty)
      "productIdsToDelete": productIdsToDelete,
  };

  String toJsonString() => json.encode(toJson());
}

class LaundryRequestUpdateResponse {
  final bool isSuccess;
  final String message;
  final int laundryRequestId;

  LaundryRequestUpdateResponse({
    required this.isSuccess,
    required this.message,
    required this.laundryRequestId,
  });

  factory LaundryRequestUpdateResponse.fromJson(Map<String, dynamic> json) =>
      LaundryRequestUpdateResponse(
        isSuccess: json["isSuccess"] ?? false,
        message: json["message"] ?? "",
        laundryRequestId: json["laundryRequestId"] ?? 0,
      );
}
