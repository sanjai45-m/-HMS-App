class ArrivalStayResponse {
  final ArrivalSection arrivalReport;
  final StayOverSection stayOver;

  ArrivalStayResponse({required this.arrivalReport, required this.stayOver});

  factory ArrivalStayResponse.fromJson(Map<String, dynamic> json) {
    return ArrivalStayResponse(
      arrivalReport: ArrivalSection.fromJson(json["arrivalReport"]),
      stayOver: StayOverSection.fromJson(json["stayOver"]),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "arrivalReport": arrivalReport.toJson(),
      "stayOver": stayOver.toJson(),
    };
  }
}

class ArrivalSection {
  final List<BookingItem> arrivalReport;
  final Pagination pagination;

  ArrivalSection({required this.arrivalReport, required this.pagination});

  factory ArrivalSection.fromJson(Map<String, dynamic> json) {
    return ArrivalSection(
      arrivalReport: (json["arrivalReport"] as List)
          .map((e) => BookingItem.fromJson(e))
          .toList(),
      pagination: Pagination.fromJson(json["pagination"]),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "arrivalReport": arrivalReport.map((e) => e.toJson()).toList(),
      "pagination": pagination.toJson(),
    };
  }
}

class StayOverSection {
  final List<BookingItem> stayOver;
  final Pagination pagination;

  StayOverSection({required this.stayOver, required this.pagination});

  factory StayOverSection.fromJson(Map<String, dynamic> json) {
    return StayOverSection(
      stayOver: (json["stayOver"] as List)
          .map((e) => BookingItem.fromJson(e))
          .toList(),
      pagination: Pagination.fromJson(json["pagination"]),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "stayOver": stayOver.map((e) => e.toJson()).toList(),
      "pagination": pagination.toJson(),
    };
  }
}

class BookingItem {
  final OverAllBookingDetails overAllBookingDetails;
  final int bookRoomMapId;
  final int bookingId;
  final String bookingCode;
  final int roomTypeId;
  final int noOfDays;
  final String roomTypeName;
  final int? roomId;
  final String checkInDate;
  final String checkOutDate;
  final int bookingStatusId;
  final String bookingStatus;
  final String roomNo;
  final int noOfAdult;
  final int noOfChild;
  final num basePrice;
  final num discountPercentage;
  final num discountPrice;
  final num totalPrice;
  final num grandTotal;
  final List<Tax> taxes;
  final List<RoomImage> roomTypeImages;
  final CustomerDetail customerDetailDto;

  BookingItem({
    required this.overAllBookingDetails,
    required this.bookRoomMapId,
    required this.bookingId,
    required this.bookingCode,
    required this.roomTypeId,
    required this.noOfDays,
    required this.roomTypeName,
    this.roomId,
    required this.checkInDate,
    required this.checkOutDate,
    required this.bookingStatusId,
    required this.bookingStatus,
    required this.roomNo,
    required this.noOfAdult,
    required this.noOfChild,
    required this.basePrice,
    required this.discountPercentage,
    required this.discountPrice,
    required this.totalPrice,
    required this.grandTotal,
    required this.taxes,
    required this.roomTypeImages,
    required this.customerDetailDto,
  });
  factory BookingItem.fromJson(Map<String, dynamic> json) {
    return BookingItem(
      overAllBookingDetails: OverAllBookingDetails.fromJson(
        json["overAllBookingDetails"] ?? {},
      ),
      bookRoomMapId: (json["bookRoomMapId"] ?? 0) is int
          ? json["bookRoomMapId"]
          : (json["bookRoomMapId"] as num?)?.toInt() ?? 0,
      bookingId: (json["bookingId"] ?? 0) is int
          ? json["bookingId"]
          : (json["bookingId"] as num?)?.toInt() ?? 0,
      bookingCode: json["bookingCode"]?.toString() ?? "",
      roomTypeId: (json["roomTypeId"] ?? 0) is int
          ? json["roomTypeId"]
          : (json["roomTypeId"] as num?)?.toInt() ?? 0,
      noOfDays: (json["noOfDays"] ?? 0) is int
          ? json["noOfDays"]
          : (json["noOfDays"] as num?)?.toInt() ?? 0,
      roomTypeName: json["roomTypeName"]?.toString() ?? "",
      roomId: json["roomId"] == null
          ? null
          : (json["roomId"] is int
                ? json["roomId"]
                : int.tryParse(json["roomId"].toString())),
      checkInDate: json["checkInDate"]?.toString() ?? "",
      checkOutDate: json["checkOutDate"]?.toString() ?? "",
      bookingStatusId: (json["bookingStatusId"] ?? 0) is int
          ? json["bookingStatusId"]
          : (json["bookingStatusId"] as num?)?.toInt() ?? 0,
      bookingStatus: json["bookingStatus"]?.toString() ?? "",
      roomNo: json["roomNo"]?.toString() ?? "N/A",
      noOfAdult: (json["noOfAdult"] ?? 0) is int
          ? json["noOfAdult"]
          : (json["noOfAdult"] as num?)?.toInt() ?? 0,
      noOfChild: (json["noOfChild"] ?? 0) is int
          ? json["noOfChild"]
          : (json["noOfChild"] as num?)?.toInt() ?? 0,
      basePrice: json["basePrice"] is num ? json["basePrice"] : 0,
      discountPercentage: json["discountPercentage"] is num
          ? json["discountPercentage"]
          : 0,
      discountPrice: json["discountPrice"] is num ? json["discountPrice"] : 0,
      totalPrice: json["totalPrice"] is num ? json["totalPrice"] : 0,
      grandTotal: json["grandTotal"] is num ? json["grandTotal"] : 0,
      taxes: json["taxes"] != null
          ? (json["taxes"] as List).map((e) => Tax.fromJson(e)).toList()
          : [],
      roomTypeImages: json["roomTypeImages"] != null
          ? (json["roomTypeImages"] as List)
                .map((e) => RoomImage.fromJson(e))
                .toList()
          : [],
      customerDetailDto: CustomerDetail.fromJson(
        json["customerDetailDto"] ?? {},
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "overAllBookingDetails": overAllBookingDetails.toJson(),
      "bookRoomMapId": bookRoomMapId,
      "bookingId": bookingId,
      "bookingCode": bookingCode,
      "roomTypeId": roomTypeId,
      "noOfDays": noOfDays,
      "roomTypeName": roomTypeName,
      "roomId": roomId,
      "checkInDate": checkInDate,
      "checkOutDate": checkOutDate,
      "bookingStatusId": bookingStatusId,
      "bookingStatus": bookingStatus,
      "roomNo": roomNo,
      "noOfAdult": noOfAdult,
      "noOfChild": noOfChild,
      "basePrice": basePrice,
      "discountPercentage": discountPercentage,
      "discountPrice": discountPrice,
      "totalPrice": totalPrice,
      "grandTotal": grandTotal,
      "taxes": taxes.map((e) => e.toJson()).toList(),
      "roomTypeImages": roomTypeImages.map((e) => e.toJson()).toList(),
      "customerDetailDto": customerDetailDto.toJson(),
    };
  }
}

class OverAllBookingDetails {
  final int bookingId;
  final int organizationId;
  final String organizationName;
  final int branchId;
  final String branchName;
  final String checkInDate;
  final String checkOutDate;
  final int adultCount;
  final int childCount;
  final int bookingStatusId;
  final String bookingStatus;
  final String source;
  final String paymentStatus;
  final num subTotal;
  final num grandTotal;
  final num totalPaidAmount;
  final String bookedDate;

  OverAllBookingDetails({
    required this.bookingId,
    required this.organizationId,
    required this.organizationName,
    required this.branchId,
    required this.branchName,
    required this.checkInDate,
    required this.checkOutDate,
    required this.adultCount,
    required this.childCount,
    required this.bookingStatusId,
    required this.bookingStatus,
    required this.source,
    required this.paymentStatus,
    required this.subTotal,
    required this.grandTotal,
    required this.totalPaidAmount,
    required this.bookedDate,
  });

  factory OverAllBookingDetails.fromJson(Map<String, dynamic> json) {
    return OverAllBookingDetails(
      bookingId: json["bookingId"],
      organizationId: json["organizationId"],
      organizationName: json["organizationName"],
      branchId: json["branchId"],
      branchName: json["branchName"],
      checkInDate: json["checkInDate"],
      checkOutDate: json["checkOutDate"],
      adultCount: json["adultCount"],
      childCount: json["childCount"],
      bookingStatusId: json["bookingStatusId"],
      bookingStatus: json["bookingStatus"],
      source: json["source"],
      paymentStatus: json["paymentStatus"],
      subTotal: json["subTotal"],
      grandTotal: json["grandTotal"],
      totalPaidAmount: json["totalPaidAmount"],
      bookedDate: json["bookedDate"],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "bookingId": bookingId,
      "organizationId": organizationId,
      "organizationName": organizationName,
      "branchId": branchId,
      "branchName": branchName,
      "checkInDate": checkInDate,
      "checkOutDate": checkOutDate,
      "adultCount": adultCount,
      "childCount": childCount,
      "bookingStatusId": bookingStatusId,
      "bookingStatus": bookingStatus,
      "source": source,
      "paymentStatus": paymentStatus,
      "subTotal": subTotal,
      "grandTotal": grandTotal,
      "totalPaidAmount": totalPaidAmount,
      "bookedDate": bookedDate,
    };
  }
}

class Tax {
  final int taxId;
  final String taxName;
  final num taxPercentage;
  final num taxAmount;

  Tax({
    required this.taxId,
    required this.taxName,
    required this.taxPercentage,
    required this.taxAmount,
  });

  factory Tax.fromJson(Map<String, dynamic> json) {
    return Tax(
      taxId: json["taxId"],
      taxName: json["taxName"],
      taxPercentage: json["taxPercentage"],
      taxAmount: json["taxAmount"],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "taxId": taxId,
      "taxName": taxName,
      "taxPercentage": taxPercentage,
      "taxAmount": taxAmount,
    };
  }
}

class RoomImage {
  final int imageId;
  final String imagePath;

  RoomImage({required this.imageId, required this.imagePath});

  factory RoomImage.fromJson(Map<String, dynamic> json) {
    return RoomImage(imageId: json["imageId"], imagePath: json["imagePath"]);
  }

  Map<String, dynamic> toJson() {
    return {"imageId": imageId, "imagePath": imagePath};
  }
}

class CustomerDetail {
  final int guestDetailId;
  final String customerName;
  final String name;
  final String email;
  final String mobile;

  CustomerDetail({
    required this.guestDetailId,
    required this.customerName,
    required this.name,
    required this.email,
    required this.mobile,
  });

  factory CustomerDetail.fromJson(Map<String, dynamic> json) {
    return CustomerDetail(
      guestDetailId: json["guestDetailId"],
      customerName: json["customerName"],
      name: json["name"],
      email: json["email"] ?? "",
      mobile: json["mobile"].toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "guestDetailId": guestDetailId,
      "customerName": customerName,
      "name": name,
      "email": email,
      "mobile": mobile,
    };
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
      total: json["total"],
      page: json["page"],
      limit: json["limit"],
      totalPages: json["totalPages"],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "total": total,
      "page": page,
      "limit": limit,
      "totalPages": totalPages,
    };
  }
}

class ArrivalReportRequest {
  final PaginationRequest pagination;
  final BookingFilter bookingFilter;

  ArrivalReportRequest({required this.pagination, required this.bookingFilter});

  factory ArrivalReportRequest.fromJson(Map<String, dynamic> json) {
    return ArrivalReportRequest(
      pagination: PaginationRequest.fromJson(json["pagination"]),
      bookingFilter: BookingFilter.fromJson(json["bookingFilter"]),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "pagination": pagination.toJson(),
      "bookingFilter": bookingFilter.toJson(),
    };
  }
}

class PaginationRequest {
  final int page;
  final int limit;

  PaginationRequest({required this.page, required this.limit});

  factory PaginationRequest.fromJson(Map<String, dynamic> json) {
    return PaginationRequest(page: json["page"], limit: json["limit"]);
  }

  Map<String, dynamic> toJson() {
    return {"page": page, "limit": limit};
  }
}

class BookingFilter {
  final int? bookingStatusId;
  final int? branchId;
  final int? roomTypeId;
  final String? bookingSource;
  final String? paymentStatus;
  final int? stayDuration;
  final String? reportType;
  final String? fromDate;
  final String? toDate;
  final String? arrivalDateFilter;
  final String? departureDateFilter;

  BookingFilter({
    this.bookingStatusId = 1,
    this.branchId,
    this.roomTypeId,
    this.bookingSource,
    this.paymentStatus,
    this.stayDuration,
    this.reportType,
    this.fromDate,
    this.toDate,
    this.arrivalDateFilter,
    this.departureDateFilter,
  });

  factory BookingFilter.fromJson(Map<String, dynamic> json) {
    return BookingFilter(
      bookingStatusId: json["bookingStatusId"],
      branchId: json["branchId"],
      roomTypeId: json["roomTypeId"],
      bookingSource: json["bookingSource"] ?? "",
      paymentStatus: json["paymentStatus"] ?? "",
      stayDuration: json["stayDuration"],
      reportType: json["reportType"] ?? "Arrival",
      fromDate: json["fromDate"],
      toDate: json["toDate"],
      arrivalDateFilter: json["arrivalDateFilter"],
      departureDateFilter: json["departureDateFilter"],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "bookingStatusId": bookingStatusId,
      "branchId": branchId,
      "roomTypeId": roomTypeId,
      "bookingSource": bookingSource ?? "",
      "paymentStatus": paymentStatus ?? "",
      "stayDuration": stayDuration,
      "reportType": reportType ?? "Arrival",
      "fromDate": fromDate,
      "toDate": toDate,
      "arrivalDateFilter": arrivalDateFilter,
      "departureDateFilter": departureDateFilter,
    };
  }
}
