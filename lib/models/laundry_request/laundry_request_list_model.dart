class LaundryRequestListRequest {
  final Pagination pagination;
  final LaundryRequestFilter filter;

  LaundryRequestListRequest({required this.pagination, required this.filter});

  Map<String, dynamic> toJson() => {
    "pagination": pagination.toJson(),
    "filter": filter.toJson(),
  };
}

class Pagination {
  final int page;
  final int limit;

  Pagination({required this.page, required this.limit});

  Map<String, dynamic> toJson() => {"page": page, "limit": limit};

  factory Pagination.fromJson(Map<String, dynamic> json) =>
      Pagination(page: json["page"] ?? 1, limit: json["limit"] ?? 10);
}

class LaundryRequestFilter {
  final int? roomId;
  final DateTime? date;
  final DateTime? exceptedDeliveryDate;
  final String? order;
  final String? orderBy;
  final bool? status;
  final bool? getAll;
  final String? search;
  final bool? isCompleted;
  final bool? isDelivered;


  LaundryRequestFilter({
    this.roomId,
    this.date,
    this.exceptedDeliveryDate,
    this.order,
    this.orderBy,
    this.status,
    this.getAll,
    this.search, this.isCompleted, this.isDelivered,
  });

  Map<String, dynamic> toJson() => {
    if (roomId != null) "roomId": roomId,
    if (date != null) "date": date?.toIso8601String(),
    if (exceptedDeliveryDate != null)
      "exceptedDeliveryDate": exceptedDeliveryDate?.toIso8601String(),
    if (isCompleted != null) "isCompleted": isCompleted,
    if (isDelivered != null) "isDelivered": isDelivered,

    if (order != null) "order": order,
    if (orderBy != null) "orderBy": orderBy,
    if (status != null) "status": status,
    if (getAll != null) "getAll": getAll,
    if (search != null) "search": search,
  };
}

class LaundryRequestListResponse {
  final String message;
  final List<LaundryRequestData> data;
  final ResponsePagination pagination;

  LaundryRequestListResponse({
    required this.message,
    required this.data,
    required this.pagination,
  });

  factory LaundryRequestListResponse.fromJson(Map<String, dynamic> json) =>
      LaundryRequestListResponse(
        message: json["message"] ?? "",
        data:
            (json["data"] as List<dynamic>?)
                ?.map((x) => LaundryRequestData.fromJson(x))
                .toList() ??
            [],
        pagination: ResponsePagination.fromJson(
          json["pagination"] as Map<String, dynamic>? ?? {},
        ),
      );
}

class LaundryRequestData {
  final int laundryRequestId;
  final String requestNo;
  final DateTime date;
  final DateTime expectedDeliveryDate;
  final int bookingRoomMapId;
  final int roomId;
  final String roomNo;
  final String? remarks;
  final List<LaundryProduct> laundryProducts;
  final List<LaundryTax> laundryTaxes;
  final double subTotal;
  final double grandTotal;
  final bool isCompleted;
  final bool isDelivered;
  final String? guestName;
  final int? contactNo;
  final DateTime createdDate;
  final DateTime updatedDate;



  LaundryRequestData({
    required this.laundryRequestId,
    required this.requestNo,
    required this.date,
    required this.expectedDeliveryDate,
    required this.bookingRoomMapId,
    required this.roomId,
    required this.roomNo,
    required this.remarks,
    required this.laundryProducts,
    required this.laundryTaxes,
    required this.subTotal,
    required this.grandTotal,
    this.isCompleted = false,
    this.isDelivered = false,
    this.guestName,
    this.contactNo,
    required this.createdDate,
    required this.updatedDate,
  });

  factory LaundryRequestData.fromJson(Map<String, dynamic> json) =>
      LaundryRequestData(
        laundryRequestId: json["laundryRequestId"] ?? 0,
        requestNo: json["requestNo"] ?? "",
        date: DateTime.parse(json["date"] ?? DateTime.now().toString()),
        expectedDeliveryDate: DateTime.parse(
          json["expectedDeliveryDate"] ?? DateTime.now().toString(),
        ),
        bookingRoomMapId: json["bookingRoomMapId"] ?? 0,
        roomId: json["roomId"] ?? 0,
        roomNo: json["roomNo"] ?? "",
        remarks: json["remarks"],
        laundryProducts:
            (json["laundryProducts"] as List<dynamic>?)
                ?.map((x) => LaundryProduct.fromJson(x))
                .toList() ??
            [],
        laundryTaxes:
            (json["laundryTaxes"] as List<dynamic>?)
                ?.map((x) => LaundryTax.fromJson(x))
                .toList() ??
            [],
        subTotal: (json["subTotal"] as num?)?.toDouble() ?? 0.0,
        grandTotal: (json["grandTotal"] as num?)?.toDouble() ?? 0.0,
        isCompleted: json["isCompleted"] ?? false,
        isDelivered: json["isDelivered"] ?? false,
        guestName: json["guestName"],
        contactNo: json["contactNo"],
        createdDate: DateTime.parse(json["createdDate"] ?? DateTime.now().toString()),
        updatedDate: DateTime.parse(json["updatedDate"] ?? DateTime.now().toString()),
      );
}

class LaundryProduct {
  final String productName;
  final String serviceName;
  final double totalPrice;
  final int laundryRequestProductId;
  final int productId;
  final int serviceId;
  final double basePrice;
  final int quantity;
final String productImage;
  LaundryProduct({
    required this.productName,
    required this.serviceName,
    required this.totalPrice,
    required this.laundryRequestProductId,
    required this.productId,
    required this.serviceId,
    required this.basePrice,
    required this.quantity,
    required this.productImage,
  });

  factory LaundryProduct.fromJson(Map<String, dynamic> json) => LaundryProduct(
    productName: json["productName"] ?? "",
    serviceName: json["serviceName"] ?? "",
    totalPrice: (json["totalPrice"] as num?)?.toDouble() ?? 0.0,
    laundryRequestProductId: json["laundryRequestProductId"] ?? 0,
    productId: json["productId"] ?? 0,
    serviceId: json["serviceId"] ?? 0,
    basePrice: (json["basePrice"] as num?)?.toDouble() ?? 0.0,
    quantity: json["quantity"] ?? 0,
    productImage: json["productImage"] ?? "",
  );
}

class LaundryTax {
  final int laundryRequestTaxId;
  final int taxId;
  final String taxName;
  final double taxPercentage;
  final double taxAmount;

  LaundryTax({
    required this.laundryRequestTaxId,
    required this.taxId,
    required this.taxName,
    required this.taxPercentage,
    required this.taxAmount,
  });

  factory LaundryTax.fromJson(Map<String, dynamic> json) => LaundryTax(
    laundryRequestTaxId: json["laundryRequestTaxId"] ?? 0,
    taxId: json["taxId"] ?? 0,
    taxName: json["taxName"] ?? "",
    taxPercentage: (json["taxPercentage"] as num?)?.toDouble() ?? 0.0,
    taxAmount: (json["taxAmount"] as num?)?.toDouble() ?? 0.0,
  );
}

class ResponsePagination {
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  ResponsePagination({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory ResponsePagination.fromJson(Map<String, dynamic> json) =>
      ResponsePagination(
        total: json["total"] ?? 0,
        page: json["page"] ?? 1,
        limit: json["limit"] ?? 10,
        totalPages: json["totalPages"] ?? 1,
      );
}
