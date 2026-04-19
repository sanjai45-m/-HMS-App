class CreatePurchaseModel {
  final String purchaseDate;
  final List<PurchaseDetail> purchaseDetails;
  final double totalCost;
  final int vendorId;
  final double subTotal;
  final double discountPercentage;
  final String? notes;
  final String dueDate;
  final List<String> documents;
  final int userId;
  final String paymentMethod;
  final double paidAmount;

  CreatePurchaseModel({
    required this.purchaseDate,
    required this.purchaseDetails,
    required this.totalCost,
    required this.vendorId,
    required this.subTotal,
    required this.discountPercentage,
    this.notes,
    required this.dueDate,
    required this.documents,
    required this.userId,
    required this.paymentMethod,
    required this.paidAmount,
  });

  Map<String, dynamic> toJson() {
    return {
      "PurchaseDate": purchaseDate,
      "PurchaseDetails": purchaseDetails.map((e) => e.toJson()).toList(),
      "TotalCost": totalCost,
      "VendorId": vendorId,
      "SubTotal": subTotal,
      "DiscountPercentage": discountPercentage,
      "Notes": notes,
      "DueDate": dueDate,
      "Documents": documents,
      "UserId": userId,
      "PaymentMethod": paymentMethod,
      "PaidAmount": paidAmount,
    };
  }
}

class PurchaseDetail {
  final int? purchaseDetailId;
  final int itemId;
  final int quantity;
  final int measurementId;
  final bool isDiscountPercentage;
  final double discount;
  final int? taxId;
  final double taxPercentage;
  final double unitCost;
  final double totalCost;
  final String description;

  PurchaseDetail({
    this.purchaseDetailId,
    required this.itemId,
    required this.quantity,
    required this.measurementId,
    required this.isDiscountPercentage,
    required this.discount,
    this.taxId,
    required this.taxPercentage,
    required this.unitCost,
    required this.totalCost,
    required this.description,
  });

  Map<String, dynamic> toJson() {
    return {
      "PurchaseDetailId": purchaseDetailId,
      "ItemId": itemId,
      "Quantity": quantity,
      "MeasurementId": measurementId,
      "IsDiscountPercentage": isDiscountPercentage,
      "Discount": discount,
      "TaxId": taxId,
      "TaxPercentage": taxPercentage,
      "UnitCost": unitCost,
      "TotalCost": totalCost,
      "Description": description,
    };
  }
}
