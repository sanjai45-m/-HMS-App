class CreateLaundryInvoiceModel {
  final int laundryVendorId;
  final DateTime laundryDate;
  final DateTime? dueDate;
  final double paidAmount;
  final String? paymentMethod;
  final int? accountId;
  final String raisedBySignature;
  final String remarks;
  final List<LaundryInvoiceItem> items;

  CreateLaundryInvoiceModel({
    required this.laundryVendorId,
    required this.laundryDate,
    this.dueDate,
    required this.paidAmount,
    this.paymentMethod,
    this.accountId,
    required this.raisedBySignature,
    required this.remarks,
    required this.items,
  });

  Map<String, dynamic> toJson() {
    return {
      "laundryVendorId": laundryVendorId,
      "laundryDate": laundryDate.toIso8601String(),
      "dueDate": dueDate?.toIso8601String(),
      "paidAmount": paidAmount,
      "paymentMethod": paymentMethod,
      "accountId": accountId,
      "raisedBySignature": raisedBySignature,
      "remarks": remarks,
      "items": items.map((e) => e.toJson()).toList(),
    };
  }
}

class LaundryInvoiceItem {
  final int laundryProductId;
  final int quantity;

  LaundryInvoiceItem({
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
