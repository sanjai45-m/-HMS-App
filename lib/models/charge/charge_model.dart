// payroll/charge/charge_model.dart
import '../../models/service/service_model.dart';
import '../../models/stay_view/stay_view_model.dart';

class ChargeRequestModel {
  final int bookRoomMapId;
  final int serviceId;
  final int quantity;
  final double basePrice;
  final double totalPrice;
  final bool status;
  final List<ChargeTaxModel> taxes;

  ChargeRequestModel({
    required this.bookRoomMapId,
    required this.serviceId,
    required this.quantity,
    required this.basePrice,
    required this.totalPrice,
    required this.status,
    required this.taxes,
  });

  Map<String, dynamic> toJson() {
    return {
      'bookRoomMapId': bookRoomMapId,
      'serviceId': serviceId,
      'quantity': quantity,
      'basePrice': basePrice,
      'totalPrice': totalPrice,
      'status': status,
      'taxes': taxes.map((tax) => tax.toJson()).toList(),
    };
  }

  // Helper method to create from service and reservation
  factory ChargeRequestModel.fromServiceAndReservation({
    required ServiceModel service,
    required RoomBookingDetail reservation,
    required int quantity,
  }) {
    final basePrice = service.serviceCost;
    final totalPrice = basePrice * quantity;

    // Calculate taxes based on service tax configuration
    final taxes = service.tax.map((tax) {
      final taxAmount = (basePrice * tax.taxPercentage / 100) * quantity;
      return ChargeTaxModel(
        taxId: tax.taxId,
        taxName: tax.taxName,
        taxPercentage: tax.taxPercentage,
        taxAmount: taxAmount,
      );
    }).toList();

    return ChargeRequestModel(
      bookRoomMapId: reservation.bookRoomMapId ?? 0,
      serviceId: service.serviceId,
      quantity: quantity,
      basePrice: basePrice,
      totalPrice: totalPrice,
      status: false, // Typically starts as pending/unbilled
      taxes: taxes,
    );
  }
}

class ChargeTaxModel {
  final int taxId;
  final String taxName;
  final double taxPercentage;
  final double taxAmount;

  ChargeTaxModel({
    required this.taxId,
    required this.taxName,
    required this.taxPercentage,
    required this.taxAmount,
  });

  Map<String, dynamic> toJson() {
    return {
      'taxId': taxId,
      'taxName': taxName,
      'taxPercentage': taxPercentage,
      'taxAmount': taxAmount,
    };
  }
}

class ChargeResponseModel {
  final bool success;
  final String message;
  final int? chargeId;

  ChargeResponseModel({
    required this.success,
    required this.message,
    this.chargeId,
  });

  factory ChargeResponseModel.fromJson(Map<String, dynamic> json) {
    return ChargeResponseModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      chargeId: json['chargeId'],
    );
  }
}
