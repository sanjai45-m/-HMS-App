class LaundryInvoicePaginationRequest {
  final int page;
  final int limit;
  final String? search;
  final String? status;
  final int? laundryVendorId;
  final bool? getAll;

  LaundryInvoicePaginationRequest({
    required this.page,
    required this.limit,
    this.search,
    this.status,
    this.laundryVendorId,
    this.getAll,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> map = {
      "pagination": {
        "page": page,
        "limit": limit,
      }
    };

    if (search != null) map["search"] = search;
    if (status != null) map["status"] = status;
    if (laundryVendorId != null) map["laundryVendorId"] = laundryVendorId;
    if (getAll != null) map["getAll"] = getAll;

    return map;
  }

}

class LaundryInvoicePaginationResponse {
  final LaundryServicePagination pagination;
  final List<LaundryInvoiceItemModel> data;

  LaundryInvoicePaginationResponse({
    required this.pagination,
    required this.data,
  });

  factory LaundryInvoicePaginationResponse.fromJson(
      Map<String, dynamic> json) {
    return LaundryInvoicePaginationResponse(
      pagination:
      LaundryServicePagination.fromJson(json["pagination"]),
      data: (json["data"] as List)
          .map((e) => LaundryInvoiceItemModel.fromJson(e))
          .toList(),
    );
  }
}


class LaundryInvoiceItemModel {
  final int laundryInvoiceId;
  final String invoiceNumber;
  final int laundryVendorId;
  final String? vendorName;
  final int? accountId;
  final String? accountName;
  final DateTime laundryDate;
  final DateTime? dueDate;
  final double totalAmount;
  final double paidAmount;
  final double balanceAmount;
  final String status;
  final String? paymentMethod;
  final String? raisedBySignature;
  final String? vendorSignature;
  final String remarks;
  final int createdBy;
  final DateTime createdDate;
  final int? updatedBy;
  final DateTime? updatedDate;
  final List<LaundryInvoiceProductItem> items;

  LaundryInvoiceItemModel({
    required this.laundryInvoiceId,
    required this.invoiceNumber,
    required this.laundryVendorId,
    this.vendorName,
    this.accountId,
    this.accountName,
    required this.laundryDate,
    this.dueDate,
    required this.totalAmount,
    required this.paidAmount,
    required this.balanceAmount,
    required this.status,
    this.paymentMethod,
    this.raisedBySignature,
    this.vendorSignature,
    required this.remarks,
    required this.createdBy,
    required this.createdDate,
    this.updatedBy,
    this.updatedDate,
    required this.items,
  });

  factory LaundryInvoiceItemModel.fromJson(Map<String, dynamic> json) {
    return LaundryInvoiceItemModel(
      laundryInvoiceId: json["laundryInvoiceId"],
      invoiceNumber: json["invoiceNumber"],
      laundryVendorId: json["laundryVendorId"],
      vendorName: json["vendorName"],
      accountId: json["accountId"],
      accountName: json["accountName"],
      laundryDate: DateTime.parse(json["laundryDate"]),
      dueDate: json["dueDate"] == null
          ? null
          : DateTime.parse(json["dueDate"]),
      totalAmount: (json["totalAmount"] as num).toDouble(),
      paidAmount: (json["paidAmount"] as num).toDouble(),
      balanceAmount: (json["balanceAmount"] as num).toDouble(),
      status: json["status"],
      paymentMethod: json["paymentMethod"],
      raisedBySignature: json["raisedBySignature"],
      vendorSignature: json["vendorSignature"],
      remarks: json["remarks"] ?? "",
      createdBy: json["createdBy"],
      createdDate: DateTime.parse(json["createdDate"]),
      updatedBy: json["updatedBy"],
      updatedDate: json["updatedDate"] == null
          ? null
          : DateTime.parse(json["updatedDate"]),
      items: (json["items"] as List? ?? [])
          .map((e) => LaundryInvoiceProductItem.fromJson(e))
          .toList(),
    );
  }
}

class LaundryInvoiceProductItem {
  final int laundryInvoiceItemId;
  final int laundryProductId;
  final String productName;
  final int quantity;
  final int receivedItem;
  final int pendingItem;
  final double rate;
  final double amount;

  LaundryInvoiceProductItem({
    required this.laundryInvoiceItemId,
    required this.laundryProductId,
    required this.productName,
    required this.quantity,
    required this.receivedItem,
    required this.pendingItem,
    required this.rate,
    required this.amount,
  });

  factory LaundryInvoiceProductItem.fromJson(Map<String, dynamic> json) {
    return LaundryInvoiceProductItem(
      laundryInvoiceItemId: json["laundryInvoiceItemId"],
      laundryProductId: json["laundryProductId"],
      productName: json["productName"],
      quantity: json["quantity"],
      receivedItem: json["receivedItem"],
      pendingItem: json["pendingItem"],
      rate: (json["rate"] as num).toDouble(),
      amount: (json["amount"] as num).toDouble(),
    );
  }
}



class LaundryServicePagination {
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  LaundryServicePagination({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory LaundryServicePagination.fromJson(Map<String, dynamic> json) {
    return LaundryServicePagination(
      total: json['total'] ?? 0,
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 20,
      totalPages: json['totalPages'] ?? 1,
    );
  }
}