class GstData {
  double? baseAmount;
  double? cgst;
  double? sgst;
  double? igst;
  double? cgstPercentage;
  double? sgstPercentage;
  double? igstPercentage;
  bool? isAdditionalDiscountPercentage;
  double? additionalDiscountValue;
  double? grandTotal;

  GstData({
    this.baseAmount,
    this.cgst,
    this.sgst,
    this.igst,
    this.cgstPercentage,
    this.sgstPercentage,
    this.igstPercentage,
    this.isAdditionalDiscountPercentage,
    this.additionalDiscountValue,
    this.grandTotal,
  });

  factory GstData.fromJson(Map<String, dynamic> json) {
    return GstData(
      baseAmount: json['baseAmount']?.toDouble(),
      cgst: json['cgst']?.toDouble(),
      sgst: json['sgst']?.toDouble(),
      igst: json['igst']?.toDouble(),
      cgstPercentage: json['cgstPercentage']?.toDouble(),
      sgstPercentage: json['sgstPercentage']?.toDouble(),
      igstPercentage: json['igstPercentage']?.toDouble(),
      isAdditionalDiscountPercentage: json['isAdditionalDiscountPercentage'],
      additionalDiscountValue: json['additionalDiscountValue']?.toDouble(),
      grandTotal: json['grandTotal']?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'baseAmount': baseAmount,
      'cgst': cgst,
      'sgst': sgst,
      'igst': igst,
      'cgstPercentage': cgstPercentage,
      'sgstPercentage': sgstPercentage,
      'igstPercentage': igstPercentage,
      'isAdditionalDiscountPercentage': isAdditionalDiscountPercentage,
      'additionalDiscountValue': additionalDiscountValue,
      'grandTotal': grandTotal,
    };
  }
}

class GstResponse {
  GstData? data;

  GstResponse({this.data});

  factory GstResponse.fromJson(Map<String, dynamic> json) {
    return GstResponse(
      data: json['data'] != null ? GstData.fromJson(json['data']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'data': data?.toJson(),
    };
  }
}