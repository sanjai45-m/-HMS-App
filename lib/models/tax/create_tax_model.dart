class CreateTaxRequest {
  String taxName;
  String description;
  double percentage;
  int branchId;

  CreateTaxRequest({
    required this.taxName,
    required this.description,
    required this.percentage,
    required this.branchId,
  });

  Map<String, dynamic> toJson() => {
    "taxName": taxName,
    "description": description,
    "percentage": percentage,
    "branchId": branchId,
  };
}

class CreateTaxResponse {
  final bool success;
  final String message;
  final TaxData? data;

  CreateTaxResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory CreateTaxResponse.fromJson(Map<String, dynamic> json) {
    // If the API only returns message, consider it successful
    // Or check for specific success indicators in your API
    final hasMessage = json['message'] != null;
    final isSuccessMessage = hasMessage &&
        (json['message'].toString().toLowerCase().contains('success') ||
            json['message'].toString().toLowerCase().contains('created'));

    return CreateTaxResponse(
      success: json['success'] ?? isSuccessMessage ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null ? TaxData.fromJson(json['data']) : null,
    );
  }
}
class TaxData {
  final int id;
  final String taxName;
  final String description;
  final double percentage;
  final int branchId;

  TaxData({
    required this.id,
    required this.taxName,
    required this.description,
    required this.percentage,
    required this.branchId,
  });

  factory TaxData.fromJson(Map<String, dynamic> json) {
    return TaxData(
      id: json['id'] ?? 0,
      taxName: json['taxName'] ?? '',
      description: json['description'] ?? '',
      percentage: json['percentage']?.toDouble() ?? 0.0,
      branchId: json['branchId'] ?? 0,
    );
  }
}