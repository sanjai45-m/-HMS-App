class PurchaseListRequest {
  final PurchaseFilter purchaseFilter;
  final int page;
  final int limit;

  PurchaseListRequest({
    required this.purchaseFilter,
    required this.page,
    required this.limit,
  });

  Map<String, dynamic> toJson() {
    return {
      "purchaseFilter": purchaseFilter.toJson(),
      "pagination": {"page": page, "limit": limit}
    };
  }
}

class PurchaseFilter {
  final int? vendorId;
  final String? fromDate;
  final String? toDate;
  final String? search;
  final String? orderBy;
  final String? order;

  PurchaseFilter({
    this.vendorId,
    this.fromDate,
    this.toDate,
    this.search,
    this.orderBy,
    this.order,
  });

  Map<String, dynamic> toJson() => {
    if (vendorId != null) "vendorId": vendorId,
    if (fromDate != null) "fromDate": fromDate,
    if (toDate != null) "toDate": toDate,
    if (search != null) "search": search,
    if (orderBy != null) "orderBy": orderBy,
    if (order != null) "order": order,
  };
}
