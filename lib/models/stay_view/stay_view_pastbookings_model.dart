class PastReservationPaginationRequest {
  final int page;
  final int limit;
  final String? bookingDate;
  final int? roomId;

  PastReservationPaginationRequest({
    required this.page,
    required this.limit,
    this.bookingDate,
    this.roomId,
  });

  Map<String, dynamic> toJson() {
    final filter = <String, dynamic>{};

    if (bookingDate != null) {
      filter["bookingDate"] = bookingDate;
    }

    if (roomId != null) {
      filter["roomId"] = roomId;
    }

    return {
      "pagination": {
        "page": page,
        "limit": limit,
      },
      "filter": filter,
    };
  }
}

class PastReservationPaginationResponse {
  final List<PastReservationRoomItem> reservations;
  final PastReservationPagination pagination;

  PastReservationPaginationResponse({
    required this.reservations,
    required this.pagination,
  });

  factory PastReservationPaginationResponse.fromJson(Map<String, dynamic> json) {
    return PastReservationPaginationResponse(
      reservations: (json['data'] as List<dynamic>?)
          ?.map((item) => PastReservationRoomItem.fromJson(item))
          .toList() ?? [],
      pagination: PastReservationPagination.fromJson(json['pagination']),
    );
  }
}

class PastReservationPagination {
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  PastReservationPagination({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory PastReservationPagination.fromJson(Map<String, dynamic> json) {
    return PastReservationPagination(
      total: json['total'] ?? 0,
      page: json['page'] ?? 0,
      limit: json['limit'] ?? 0,
      totalPages: json['totalPages'] ?? 0,
    );
  }
}

class PastReservationRoomItem {
  final BookingDetails overAllBookingDetails;
  final int bookRoomMapId;
  final int bookingId;
  final String bookingCode;
  final int roomTypeId;
  final String roomTypeName;
  final int roomId;
  final DateTime checkInDate;
  final DateTime checkOutDate;
  final int bookingStatusId;
  final String bookingStatus;
  final String roomNo;
  final int noOfAdult;
  final int noOfChild;
  final int priority;
  final double basePrice;
  final double discountPercentage;
  final double discountPrice;
  final double totalPrice;
  final bool isAdditionalDiscountPercentage;
  final double additionalDiscountValue;
  final double totalPaid;
  final double grandTotal;
  final List<Tax> taxes;
  final List<AddOnDetail> addOnDetails;
  final List<PackageDetail> packageDetails;
  final List<StayViewServiceDetail> serviceDetails;
  final List<RoomImage> roomTypeImages;
  final List<OrderDetail> orderDetails;
  final CustomerDetail customerDetailDto;

  PastReservationRoomItem({
    required this.overAllBookingDetails,
    required this.bookRoomMapId,
    required this.bookingId,
    required this.bookingCode,
    required this.roomTypeId,
    required this.roomTypeName,
    required this.roomId,
    required this.checkInDate,
    required this.checkOutDate,
    required this.bookingStatusId,
    required this.bookingStatus,
    required this.roomNo,
    required this.noOfAdult,
    required this.noOfChild,
    required this.priority,
    required this.basePrice,
    required this.discountPercentage,
    required this.discountPrice,
    required this.totalPrice,
    required this.isAdditionalDiscountPercentage,
    required this.additionalDiscountValue,
    required this.totalPaid,
    required this.grandTotal,
    required this.taxes,
    required this.addOnDetails,
    required this.packageDetails,
    required this.serviceDetails,
    required this.roomTypeImages,
    required this.orderDetails,
    required this.customerDetailDto,
  });

  factory PastReservationRoomItem.fromJson(Map<String, dynamic> json) {
    return PastReservationRoomItem(
      overAllBookingDetails: BookingDetails.fromJson(
        json['overAllBookingDetails'] ?? {},
      ),
      bookRoomMapId: json['bookRoomMapId'] ?? 0,
      bookingId: json['bookingId'] ?? 0,
      bookingCode: json['bookingCode'] ?? '',
      roomTypeId: json['roomTypeId'] ?? 0,
      roomTypeName: json['roomTypeName'] ?? '',
      roomId: json['roomId'] ?? 0,
      checkInDate: DateTime.parse(json['checkInDate']),
      checkOutDate: DateTime.parse(json['checkOutDate']),
      bookingStatusId: json['bookingStatusId'] ?? 0,
      bookingStatus: json['bookingStatus'] ?? '',
      roomNo: json['roomNo'] ?? '',
      noOfAdult: json['noOfAdult'] ?? 0,
      noOfChild: json['noOfChild'] ?? 0,
      priority: json['priority'] ?? 0,
      basePrice: (json['basePrice'] as num?)?.toDouble() ?? 0,
      discountPercentage: (json['discountPercentage'] as num?)?.toDouble() ?? 0,
      discountPrice: (json['discountPrice'] as num?)?.toDouble() ?? 0,
      totalPrice: (json['totalPrice'] as num?)?.toDouble() ?? 0,
      isAdditionalDiscountPercentage:
      json['isAdditionalDiscountPercentage'] ?? false,
      additionalDiscountValue:
      (json['additionalDiscountValue'] as num?)?.toDouble() ?? 0.0,
      totalPaid: (json['totalPaid'] as num?)?.toDouble() ?? 0,
      grandTotal: (json['grandTotal'] as num?)?.toDouble() ?? 0,
      taxes: (json['taxes'] as List<dynamic>? ?? [])
          .map((e) => Tax.fromJson(e))
          .toList(),
      addOnDetails: (json['addOnDetails'] as List<dynamic>? ?? [])
          .map((e) => AddOnDetail.fromJson(e))
          .toList(),
      packageDetails: (json['packageDetails'] as List<dynamic>? ?? [])
          .map((e) => PackageDetail.fromJson(e))
          .toList(),
      serviceDetails: (json['serviceDetails'] as List<dynamic>? ?? [])
          .map((e) => StayViewServiceDetail.fromJson(e))
          .toList(),
      roomTypeImages: (json['roomTypeImages'] as List<dynamic>? ?? [])
          .map((e) => RoomImage.fromJson(e))
          .toList(),
      orderDetails: (json['orderDetails'] as List<dynamic>? ?? [])
          .map((e) => OrderDetail.fromJson(e))
          .toList(),
      customerDetailDto: CustomerDetail.fromJson(
        json['customerDetailDto'] ?? {},
      ),
    );
  }
}

class BookingDetails {
  final int bookingId;
  final int branchId;
  final String branchName;
  final DateTime checkInDate;
  final DateTime checkOutDate;
  final int? agentId;
  final String agentName;
  final int adultCount;
  final int childCount;
  final int noOfDays;
  final int totalNoOfRoom;
  final int bookingStatusId;
  final String bookingStatus;
  final String source;
  final String gstNo;
  final String bookedBy;
  final String paymentType;
  final String paymentStatus;
  final String billTo;
  final String specialRequest;
  final double subTotal;
  final bool isDiscountPercentage;
  final bool isVipGuest;
  final double discount;
  final double grandTotal;
  final double totalPaidAmount;
  final DateTime bookedDate;
  final List<PaymentInfo> paymentDetails;
  final bool? isOtaBooking;

  BookingDetails({
    required this.bookingId,
    required this.branchId,
    required this.branchName,
    required this.checkInDate,
    required this.checkOutDate,
    this.agentId,
    required this.agentName,
    required this.adultCount,
    required this.childCount,
    required this.noOfDays,
    required this.totalNoOfRoom,
    required this.bookingStatusId,
    required this.bookingStatus,
    required this.source,
    required this.gstNo,
    required this.bookedBy,
    required this.paymentType,
    required this.paymentStatus,
    required this.billTo,
    required this.specialRequest,
    required this.subTotal,
    required this.isDiscountPercentage,
    required this.isVipGuest,
    required this.discount,
    required this.grandTotal,
    required this.totalPaidAmount,
    required this.bookedDate,
    required this.paymentDetails,
    this.isOtaBooking,
  });

  factory BookingDetails.fromJson(Map<String, dynamic> json) {
    return BookingDetails(
      bookingId: json['bookingId'] ?? 0,
      branchId: json['branchId'] ?? 0,
      branchName: json['branchName'] ?? '',
      checkInDate: DateTime.parse(json['checkInDate']),
      checkOutDate: DateTime.parse(json['checkOutDate']),
      agentId: json['agentId'],
      agentName: json['agentName'] ?? '',
      adultCount: json['adultCount'] ?? 0,
      childCount: json['childCount'] ?? 0,
      noOfDays: json['noOfDays'] ?? 0,
      totalNoOfRoom: json['totalNoOfRoom'] ?? 0,
      bookingStatusId: json['bookingStatusId'] ?? 0,
      bookingStatus: json['bookingStatus'] ?? '',
      source: json['source'] ?? '',
      gstNo: json['gstNo'] ?? '',
      bookedBy: json['bookedBy'] ?? '',
      paymentType: json['paymentType'] ?? '',
      paymentStatus: json['paymentStatus'] ?? '',
      billTo: json['billTo'] ?? '',
      specialRequest: json['specialRequest'] ?? '',
      subTotal: (json['subTotal'] as num?)?.toDouble() ?? 0,
      isDiscountPercentage: json['isDiscountPercentage'] ?? false,
      isVipGuest: json['isVipGuest'] ?? false,
      discount: (json['discount'] as num?)?.toDouble() ?? 0,
      grandTotal: (json['grandTotal'] as num?)?.toDouble() ?? 0,
      totalPaidAmount: (json['totalPaidAmount'] as num?)?.toDouble() ?? 0,
      bookedDate: DateTime.parse(json['bookedDate']),
      paymentDetails: (json['paymentDetails'] as List)
          .map((e) => PaymentInfo.fromJson(e))
          .toList(),
      isOtaBooking: json['isOtaBooking'],
    );
  }
}

class PaymentInfo {
  final int paymentId;
  final int referenceId;
  final String? referenceType;
  final double paidAmount;
  final String paymentType;
  final DateTime? paymentDate;

  PaymentInfo({
    required this.paymentId,
    required this.referenceId,
    this.referenceType,
    required this.paidAmount,
    required this.paymentType,
    this.paymentDate,
  });

  factory PaymentInfo.fromJson(Map<String, dynamic> json) {
    DateTime? pd;
    if (json['paymentDate'] != null) {
      try {
        pd = DateTime.parse(json['paymentDate']);
      } catch (_) {
        pd = null;
      }
    }
    return PaymentInfo(
      paymentId: json['paymentId'] ?? 0,
      referenceId: json['referenceId'] ?? 0,
      referenceType: json['referenceType'],
      paidAmount:
      (json['paidamount'] as num?)?.toDouble() ??
          (json['paidAmount'] as num?)?.toDouble() ??
          0.0,
      paymentType: json['paymentType'] ?? '',
      paymentDate: pd,
    );
  }
}

class Tax {
  final int taxId;
  final String taxName;
  final double taxPercentage;
  final double taxAmount;

  Tax({
    required this.taxId,
    required this.taxName,
    required this.taxPercentage,
    required this.taxAmount,
  });

  factory Tax.fromJson(Map<String, dynamic> json) {
    return Tax(
      taxId: json['taxId'] ?? 0,
      taxName: json['taxName'] ?? '',
      taxPercentage: (json['taxPercentage'] as num?)?.toDouble() ?? 0.0,
      taxAmount: (json['taxAmount'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class AddOnDetail {
  final int bookingAddOnMapId;
  final int addOnId;
  final String addOnName;
  final double basedPrice;
  final double totalPrice;
  final List<Tax> taxes;

  AddOnDetail({
    required this.bookingAddOnMapId,
    required this.addOnId,
    required this.addOnName,
    required this.basedPrice,
    required this.totalPrice,
    required this.taxes,
  });

  factory AddOnDetail.fromJson(Map<String, dynamic> json) {
    return AddOnDetail(
      bookingAddOnMapId: json['bookingAddOnMapId'] ?? 0,
      addOnId: json['addOnId'] ?? 0,
      addOnName: json['addOnName'] ?? '',
      basedPrice: (json['basedPrice'] as num?)?.toDouble() ?? 0.0,
      totalPrice: (json['totalPrice'] as num?)?.toDouble() ?? 0.0,
      taxes:
      (json['taxes'] as List<dynamic>?)
          ?.map((item) => Tax.fromJson(item))
          .toList() ??
          [],
    );
  }
}

class PackageDetail {
  final int bookingPackageMapId;
  final int packageId;
  final String packageName;
  final int noOfDays;
  final int totalNoOfPerson;
  final double basePrice;
  final double discountPercentage;
  final double discountPrice;
  final double totalPrice;
  final List<Tax> taxes;
  final List<PackageImage> images;

  PackageDetail({
    required this.bookingPackageMapId,
    required this.packageId,
    required this.packageName,
    required this.noOfDays,
    required this.totalNoOfPerson,
    required this.basePrice,
    required this.discountPercentage,
    required this.discountPrice,
    required this.totalPrice,
    required this.taxes,
    required this.images,
  });

  factory PackageDetail.fromJson(Map<String, dynamic> json) {
    return PackageDetail(
      bookingPackageMapId: json['bookingPackageMapId'] ?? 0,
      packageId: json['packageId'] ?? 0,
      packageName: json['packageName'] ?? '',
      noOfDays: json['noOfDays'] ?? 0,
      totalNoOfPerson: json['totalNoOfPerson'] ?? 0,
      basePrice: (json['basePrice'] as num?)?.toDouble() ?? 0.0,
      discountPercentage:
      (json['discountPercentage'] as num?)?.toDouble() ?? 0.0,
      discountPrice: (json['discountPrice'] as num?)?.toDouble() ?? 0.0,
      totalPrice: (json['totalPrice'] as num?)?.toDouble() ?? 0.0,
      taxes:
      (json['taxes'] as List<dynamic>?)
          ?.map((item) => Tax.fromJson(item))
          .toList() ??
          [],
      images:
      (json['images'] as List<dynamic>?)
          ?.map((item) => PackageImage.fromJson(item))
          .toList() ??
          [],
    );
  }
}

class PackageImage {
  final int imageId;
  final String imagePath;

  PackageImage({required this.imageId, required this.imagePath});

  factory PackageImage.fromJson(Map<String, dynamic> json) {
    return PackageImage(
      imageId: json['imageId'] ?? 0,
      imagePath: json['imagePath'] ?? '',
    );
  }
}

class StayViewServiceDetail {
  final int bookingServiceMapId;
  final int serviceId;
  final String serviceName;
  final int quantity;
  final double basePrice;
  final double totalPrice;
  final List<StayViewServiceTaxDetail> serviceTaxDetails;

  StayViewServiceDetail({
    required this.bookingServiceMapId,
    required this.serviceId,
    required this.serviceName,
    required this.quantity,
    required this.basePrice,
    required this.totalPrice,
    required this.serviceTaxDetails,
  });

  factory StayViewServiceDetail.fromJson(Map<String, dynamic> json) {
    return StayViewServiceDetail(
      bookingServiceMapId: json["bookingServiceMapId"] ?? 0,
      serviceId: json["serviceId"] ?? 0,
      serviceName: json["serviceName"] ?? '',
      quantity: json["quantity"] ?? 0,
      basePrice: (json["basePrice"] as num?)?.toDouble() ?? 0.0,
      totalPrice: (json["totalPrice"] as num?)?.toDouble() ?? 0.0,
      serviceTaxDetails:
      (json['serviceTaxDetails'] as List<dynamic>?)
          ?.map((item) => StayViewServiceTaxDetail.fromJson(item))
          .toList() ??
          [],
    );
  }
}

class StayViewServiceTaxDetail {
  final int taxId;
  final String taxName;
  final double taxPercentage;
  final double taxAmount;

  StayViewServiceTaxDetail({
    required this.taxId,
    required this.taxName,
    required this.taxPercentage,
    required this.taxAmount,
  });

  factory StayViewServiceTaxDetail.fromJson(Map<String, dynamic> json) {
    return StayViewServiceTaxDetail(
      taxId: json['taxId'] ?? 0,
      taxName: json['taxName'] ?? '',
      taxPercentage: (json['taxPercentage'] as num?)?.toDouble() ?? 0.0,
      taxAmount: (json['taxAmount'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class RoomImage {
  final int imageId;
  final String imagePath;

  RoomImage({required this.imageId, required this.imagePath});

  factory RoomImage.fromJson(Map<String, dynamic> json) {
    return RoomImage(
      imageId: json['imageId'] ?? 0,
      imagePath: json['imagePath'] ?? '',
    );
  }
}

class OrderDetail {
  final int orderId;
  final String orderNo;
  final String guestName;
  final int branchId;
  final int restaurantId;
  final int bookRoomMapId;
  final String branchName;
  final String restaurantName;
  final int phone;
  final String tableNo;
  final String roomNo;
  final String orderSource;
  final String specialInstructions;
  final double subTotal;
  final double totalPrice;
  final DateTime createdDate;
  final int orderStatusId;
  final String orderStatusName;
  final List<FoodDetail> foodDetails;

  OrderDetail({
    required this.orderId,
    required this.orderNo,
    required this.guestName,
    required this.branchId,
    required this.restaurantId,
    required this.bookRoomMapId,
    required this.branchName,
    required this.restaurantName,
    required this.phone,
    required this.tableNo,
    required this.roomNo,
    required this.orderSource,
    required this.specialInstructions,
    required this.subTotal,
    required this.totalPrice,
    required this.createdDate,
    required this.orderStatusId,
    required this.orderStatusName,
    required this.foodDetails,
  });

  factory OrderDetail.fromJson(Map<String, dynamic> json) {
    return OrderDetail(
      orderId: json['orderId'] ?? 0,
      orderNo: json['orderNo'] ?? '',
      guestName: json['guestName'] ?? '',
      branchId: json['branchId'] ?? 0,
      restaurantId: json['restaurantId'] ?? 0,
      bookRoomMapId: json['bookRoomMapId'] ?? 0,
      branchName: json['branchName'] ?? '',
      restaurantName: json['restaurantName'] ?? '',
      phone: json['phone'] ?? 0,
      tableNo: json['tableNo'] ?? '',
      roomNo: json['roomNo'] ?? '',
      orderSource: json['orderSource'] ?? '',
      specialInstructions: json['specialInstructions'] ?? '',
      subTotal: (json['subTotal'] as num?)?.toDouble() ?? 0.0,
      totalPrice: (json['totalPrice'] as num?)?.toDouble() ?? 0.0,
      createdDate: DateTime.parse(
        json['createdDate'] ?? DateTime.now().toIso8601String(),
      ),
      orderStatusId: json['orderStatusId'] ?? 0,
      orderStatusName: json['orderStatusName'] ?? '',
      foodDetails:
      (json['foodDetails'] as List<dynamic>?)
          ?.map((item) => FoodDetail.fromJson(item))
          .toList() ??
          [],
    );
  }
}

class CustomerDetail {
  final int guestDetailId;
  final int customerId;
  final String customerName;
  final String name;
  final String email;
  final String gender;
  final int mobile;
  final String? dateOfBirth;
  final String country;
  final String state;
  final String city;
  final String address;
  final String? specialRequest;
  final bool primaryGuest;
  final List<StayViewDocumentDetails> documents;

  CustomerDetail({
    required this.guestDetailId,
    required this.customerId,
    required this.customerName,
    required this.name,
    required this.email,
    required this.gender,
    required this.mobile,
    this.dateOfBirth,
    required this.country,
    required this.state,
    required this.city,
    required this.address,
    this.specialRequest,
    required this.primaryGuest,
    required this.documents,
  });

  factory CustomerDetail.fromJson(Map<String, dynamic> json) {
    return CustomerDetail(
      guestDetailId: json['guestDetailId'] ?? 0,
      customerId: json['customerId'] ?? 0,
      customerName: json['customerName'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      gender: json['gender'] ?? '',
      mobile: json['mobile'] ?? 0,
      dateOfBirth: json['dateOfBirth'],
      country: json['country'] ?? '',
      state: json['state'] ?? '',
      city: json['city'] ?? '',
      address: json['address'] ?? '',
      specialRequest: json['specialRequest'],
      primaryGuest: json['primaryGuest'] ?? false,
      documents:
      (json['documents'] as List<dynamic>?)
          ?.map((item) => StayViewDocumentDetails.fromJson(item))
          .toList() ??
          [],
    );
  }
}

class StayViewDocumentDetails {
  final int documentId;
  final String documentType;
  final String? documentUrl;
  final double? size;
  final String idNumber;

  StayViewDocumentDetails({
    required this.documentId,
    required this.documentType,
    this.documentUrl,
    this.size,
    required this.idNumber,
  });

  factory StayViewDocumentDetails.fromJson(Map<String, dynamic> json) {
    return StayViewDocumentDetails(
      documentId: json["documentId"] ?? 0,
      documentType: json["documentType"] ?? '',
      documentUrl: json["documentUrl"],
      size: json["size"] == null ? null : (json["size"] as num).toDouble(),
      idNumber: json["idNumber"] ?? '',
    );
  }
}

class FoodDetail {
  final int foodId;
  final String foodName;
  final String foodImage;
  final int quantity;
  final double price;
  final double? discountedPrice; // Make this nullable
  final double discountPercentage;
  final List<FoodTax> taxes;

  FoodDetail({
    required this.foodId,
    required this.foodName,
    required this.foodImage,
    required this.quantity,
    required this.price,
    this.discountedPrice, // Nullable
    required this.discountPercentage,
    required this.taxes,
  });

  factory FoodDetail.fromJson(Map<String, dynamic> json) {
    return FoodDetail(
      foodId: json['foodId'] ?? 0,
      foodName: json['foodName'] ?? '',
      foodImage: json['foodImage'] ?? '',
      quantity: json['quantity'] ?? 0,
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      discountedPrice: (json['discountedPrice'] as num?)?.toDouble(),
      discountPercentage:
      (json['discountPercentage'] as num?)?.toDouble() ?? 0.0,
      taxes:
      (json['taxes'] as List<dynamic>?)
          ?.map((item) => FoodTax.fromJson(item))
          .toList() ??
          [],
    );
  }
}

class FoodTax {
  final int taxId;
  final String taxName;
  final double taxPercentage;
  final double taxAmount;

  FoodTax({
    required this.taxId,
    required this.taxName,
    required this.taxPercentage,
    required this.taxAmount,
  });

  factory FoodTax.fromJson(Map<String, dynamic> json) {
    return FoodTax(
      taxId: json['taxId'] ?? 0,
      taxName: json['taxName'] ?? '',
      taxPercentage: (json['taxPercentage'] as num?)?.toDouble() ?? 0.0,
      taxAmount: (json['taxAmount'] as num?)?.toDouble() ?? 0.0,
    );
  }
}