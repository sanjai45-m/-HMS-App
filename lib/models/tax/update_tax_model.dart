
import 'package:hms_backoffice/models/tax/tax_model.dart';

class UpdateTaxRequest {
  final int taxId;
  final String taxName;
  final String description;
  final double percentage;
  final bool status;
  final int branchId;

  UpdateTaxRequest({
    required this.taxId,
    required this.taxName,
    required this.description,
    required this.percentage,
    required this.status,
    required this.branchId,
  });

  Map<String, dynamic> toJson() {
    return {
      'taxId': taxId,
      'taxName': taxName,
      'description': description,
      'percentage': percentage,
      'status': status,
      'branchId': branchId,
    };
  }
}

class UpdateTaxResponse {
  final String message;
  final TaxModel tax;

  UpdateTaxResponse({
    required this.message,
    required this.tax,
  });

  factory UpdateTaxResponse.fromJson(Map<String, dynamic> json) {
    return UpdateTaxResponse(
      message: json['message'],
      tax: TaxModel.fromJson(json['tax']),
    );
  }
}