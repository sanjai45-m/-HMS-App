class UpdateLaundryInvoiceModel {
  final int laundryInvoiceId;
  final int laundryVendorId;
  final DateTime laundryDate;
  final DateTime? dueDate;
  final double paidAmount;
  final double totalAmount;
  final String? paymentMethod;
  final int? accountId;
  final String? raisedBySignature;
  final String? vendorSignature;
  final String remarks;
  final List<UpdateLaundryInvoiceItem> items;

  UpdateLaundryInvoiceModel({
    required this.laundryInvoiceId,
    required this.laundryVendorId,
    required this.laundryDate,
    this.dueDate,
    required this.paidAmount,
    required this.totalAmount,
    this.paymentMethod,
    this.accountId,
     this.raisedBySignature,
     this.vendorSignature,
    required this.remarks,
    required this.items,
  });

  Map<String, dynamic> toJson() {
    return {
      "laundryInvoiceId": laundryInvoiceId,
      "laundryVendorId": laundryVendorId,
      "laundryDate": laundryDate.toIso8601String(),
      "dueDate": dueDate?.toIso8601String(),
      "paidAmount": paidAmount,
      "totalAmount": totalAmount,
      "paymentMethod": paymentMethod,
      "accountId": accountId,
      "raisedBySignature": raisedBySignature,
      "vendorSignature": vendorSignature,
      "remarks": remarks,
      "items": items.map((e) => e.toJson()).toList(),
    };
  }
}

class UpdateLaundryInvoiceItem {
  final int laundryProductId;
  final int quantity;

  UpdateLaundryInvoiceItem({
    required this.laundryProductId,
    required this.quantity,
  });

  Map<String, dynamic> toJson() {
    return {
      "laundryProductId": laundryProductId,
      "quantity": quantity,
    };
  }
}