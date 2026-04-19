class PurchaseListResponse {
  final List<PurchaseItem> purchases;
  final Pagination pagination;

  PurchaseListResponse({required this.purchases, required this.pagination});

  factory PurchaseListResponse.fromJson(Map<String, dynamic> json) {
    return PurchaseListResponse(
      purchases: (json['purchases'] as List<dynamic>)
          .map((e) => PurchaseItem.fromJson(e))
          .toList(),
      pagination: Pagination.fromJson(json['pagination']),
    );
  }
}

class PurchaseItem {
  final int purchaseId;
  final String purchaseNumber;
  final String purchaseDate;
  final int vendorId;
  final String vendorName;
  final double subTotal;
  final double totalCost;
  final double paidAmount;
  final double balanceAmount;
  final double? discountPercentage;
  final int? paymentStatusId;
  final String? paymentStatus; // Changed to nullable
  final String? notes;
  final String? dueDate;
  final String? createdDate;
  final List<PurchaseDetail> details;
  final List<PurchaseDocument> documents;
  final List<PurchasePayments> payments;

  PurchaseItem({
    required this.purchaseId,
    required this.purchaseNumber,
    required this.purchaseDate,
    required this.vendorId,
    required this.vendorName,
    required this.subTotal,
    required this.totalCost,
    required this.paidAmount,
    required this.balanceAmount,
    this.discountPercentage,
    this.paymentStatusId,
    this.paymentStatus, // Changed to nullable
    this.notes,
    this.dueDate,
    this.createdDate,
    required this.details,
    required this.documents,
    required this.payments,
  });

  factory PurchaseItem.fromJson(Map<String, dynamic> json) {
    return PurchaseItem(
      purchaseId: json['purchaseId'] ?? 0,
      purchaseNumber: json['purchaseNumber'] ?? '',
      purchaseDate: json['purchaseDate'] ?? '',
      vendorId: json['vendorId'] ?? 0,
      vendorName: json['vendorName'] ?? '',
      subTotal: (json['subTotal'] ?? 0).toDouble(),
      totalCost: (json['totalCost'] ?? 0).toDouble(),
      paidAmount: (json['paidAmount'] ?? 0).toDouble(),
      balanceAmount: (json['balanceAmount'] ?? 0).toDouble(),
      discountPercentage: json['discountPercentage'] != null
          ? (json['discountPercentage'] as num).toDouble()
          : null,
      paymentStatusId: json['paymentStatusId'],
      paymentStatus: json['paymentStatus']?.toString(), // Handle null
      notes: json['notes'],
      dueDate: json['dueDate'],
      createdDate: json['createdDate'],
      details:
          (json['details'] as List<dynamic>?)
              ?.map((e) => PurchaseDetail.fromJson(e))
              .toList() ??
          [],
      documents:
          (json['documents'] as List<dynamic>?)
              ?.map((e) => PurchaseDocument.fromJson(e))
              .toList() ??
          [],
      payments:
          (json['payments'] as List<dynamic>?)
              ?.map((e) => PurchasePayments.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class PurchaseDetail {
  final int purchaseDetailId;
  final int itemId;
  final String itemName;
  final String itemImage;
  final double quantity;
  final double unitCost;
  final double totalCost;
  final bool isDiscountPercentage;
  final double discount;
  final int? taxId;
  final String taxName;
  final double taxPercentage;
  final double taxAmount;
  final int measurementId;
  final String measurementName;
  final String description;

  PurchaseDetail({
    required this.purchaseDetailId,
    required this.itemId,
    required this.itemName,
    required this.itemImage,
    required this.quantity,
    required this.unitCost,
    required this.totalCost,
    required this.discount,
    required this.isDiscountPercentage,
    this.taxId,
    required this.taxName,
    required this.taxPercentage,
    required this.taxAmount,
    required this.measurementId,
    required this.measurementName,
    required this.description,
  });

  factory PurchaseDetail.fromJson(Map<String, dynamic> json) {
    return PurchaseDetail(
      purchaseDetailId: json['purchaseDetailId'] ?? 0,
      itemId: json['itemId'] ?? 0,
      itemName: json['itemName'] ?? '',
      itemImage: json['itemImage'] ?? '',
      quantity: (json['quantity'] ?? 0).toDouble(),
      unitCost: (json['unitCost'] ?? 0).toDouble(),
      totalCost: (json['totalCost'] ?? 0).toDouble(),
      discount: (json['discount'] ?? 0).toDouble(),
      isDiscountPercentage: json['isDiscountPercentage'] ?? false,
      taxId: json['taxId'],
      taxName: json['taxName'] ?? '',
      taxPercentage: (json['taxPercentage'] ?? 0).toDouble(),
      taxAmount: (json['taxAmount'] ?? 0).toDouble(),
      measurementId: json['measurementId'] ?? 0,
      measurementName: json['measurementName'] ?? '',
      description: json['description'] ?? '',
    );
  }
}

class PurchaseDocument {
  final int docId;
  final String document;

  PurchaseDocument({required this.docId, required this.document});

  factory PurchaseDocument.fromJson(Map<String, dynamic> json) {
    return PurchaseDocument(
      docId: json['docId'] ?? 0,
      document: json['document'] ?? '',
    );
  }
}

class PurchasePayments {
  final int paymentId;
  final int referenceId;
  final String referenceType;
  final double paidAmount; // Changed from String to double
  final String paymentType;
  final String paymentDate;

  PurchasePayments({
    required this.paymentId,
    required this.referenceId,
    required this.referenceType,
    required this.paidAmount, // Changed from String to double
    required this.paymentType,
    required this.paymentDate,
  });

  factory PurchasePayments.fromJson(Map<String, dynamic> json) {
    return PurchasePayments(
      paymentId: json['paymentId'] ?? 0,
      referenceId: json['referenceId'] ?? 0,
      referenceType: json['referenceType'] ?? '',
      paidAmount: (json['paidamount'] ?? 0)
          .toDouble(), // Handle number to double conversion
      paymentType: json['paymentType'] ?? '',
      paymentDate: json['paymentDate'] ?? '',
    );
  }
}

class Pagination {
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  Pagination({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) {
    return Pagination(
      total: json['total'] ?? 0,
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 20,
      totalPages: json['totalPages'] ?? 1,
    );
  }
}
