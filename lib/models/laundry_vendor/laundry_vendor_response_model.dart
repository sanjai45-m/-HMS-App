import 'dart:convert';

LaundryVendorResponse laundryVendorResponseFromJson(String str) =>
    LaundryVendorResponse.fromJson(json.decode(str));

String laundryVendorResponseToJson(LaundryVendorResponse data) =>
    json.encode(data.toJson());

class LaundryVendorResponse {
  final String message;
  final Data data;

  LaundryVendorResponse({required this.message, required this.data});

  factory LaundryVendorResponse.fromJson(Map<String, dynamic> json) =>
      LaundryVendorResponse(
        message: json["message"],
        data: Data.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {"message": message, "data": data.toJson()};
}

class Data {
  final Pagination pagination;
  final List<LaundryVendorItem> data;

  Data({required this.pagination, required this.data});

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    pagination: Pagination.fromJson(json["pagination"]),
    data: List<LaundryVendorItem>.from(
      json["data"].map((x) => LaundryVendorItem.fromJson(x)),
    ),
  );

  Map<String, dynamic> toJson() => {
    "pagination": pagination.toJson(),
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
  };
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

  factory Pagination.fromJson(Map<String, dynamic> json) => Pagination(
    total: json["total"],
    page: json["page"],
    limit: json["limit"],
    totalPages: json["totalPages"],
  );

  Map<String, dynamic> toJson() => {
    "total": total,
    "page": page,
    "limit": limit,
    "totalPages": totalPages,
  };
}

class LaundryVendorItem {
  final int laundryVendorId;
  final String vendorName;
  final String contactPerson;
  final String mobileNumber;
  final String email;
  final String address;
  final String gstNumber;
  final bool status;
  final DateTime createdDate;

  LaundryVendorItem({
    required this.laundryVendorId,
    required this.vendorName,
    required this.contactPerson,
    required this.mobileNumber,
    required this.email,
    required this.address,
    required this.gstNumber,
    required this.status,
    required this.createdDate,
  });

  factory LaundryVendorItem.fromJson(Map<String, dynamic> json) =>
      LaundryVendorItem(
        laundryVendorId: json["laundryVendorId"],
        vendorName: json["vendorName"],
        contactPerson: json["contactPerson"],
        mobileNumber: json["mobileNumber"],
        email: json["email"],
        address: json["address"],
        gstNumber: json["gstNumber"],
        status: json["status"],
        createdDate: DateTime.parse(json["createdDate"]),
      );

  Map<String, dynamic> toJson() => {
    "laundryVendorId": laundryVendorId,
    "vendorName": vendorName,
    "contactPerson": contactPerson,
    "mobileNumber": mobileNumber,
    "email": email,
    "address": address,
    "gstNumber": gstNumber,
    "status": status,
    "createdDate": createdDate.toIso8601String(),
  };
}
