class ReceiveLaundryItemModel {
  final int laundryInvoiceItemId;
  final int receivedQty;

  ReceiveLaundryItemModel({
    required this.laundryInvoiceItemId,
    required this.receivedQty,
  });

  Map<String, dynamic> toJson() {
    return {
      "laundryInvoiceItemId": laundryInvoiceItemId,
      "receivedQty": receivedQty,
    };
  }
}
