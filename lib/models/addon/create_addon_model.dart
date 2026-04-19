import 'dart:convert';

class CreateAddOnRequest {
  final String addOnName;
  final String description;
  final bool isThisFree;
  final double price;
  final int branchId;
  final String taxJson;

  CreateAddOnRequest({
    required this.addOnName,
    required this.description,
    required this.isThisFree,
    required this.price,
    required this.branchId,
    required this.taxJson,
  });

  Map<String, dynamic> toJson() {
    return {
      'addOnName': addOnName,
      'description': description,
      'isThisFree': isThisFree,
      'price': price,
      'branchId': branchId,
      'taxJson': taxJson,
    };
  }
}

class CreateAddOnResponse {
  final String message;

  CreateAddOnResponse({
    required this.message,
  });

  factory CreateAddOnResponse.fromJson(Map<String, dynamic> json) {
    return CreateAddOnResponse(
      message: json['message'] ?? '',
    );
  }
}

// Tax model for handling tax JSON
class AddOnTax {
  final int taxId;
  final String taxName;
  final double taxPercentage;

  AddOnTax({
    required this.taxId,
    required this.taxName,
    required this.taxPercentage,
  });

  Map<String, dynamic> toJson() {
    return {
      'taxId': taxId,
      'taxName': taxName,
      'taxPercentage': taxPercentage,
    };
  }

  String toJsonString() {
    return jsonEncode(toJson());
  }
}

class AddOnTaxList {
  final List<AddOnTax> taxes;

  AddOnTaxList({required this.taxes});

  String toJsonString() {
    return jsonEncode(taxes.map((tax) => tax.toJson()).toList());
  }
}