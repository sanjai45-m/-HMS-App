class NewBookingRoomMapResponse {
  final NewBookingRoomMapData data;

  NewBookingRoomMapResponse({required this.data});

  factory NewBookingRoomMapResponse.fromJson(Map<String, dynamic> json) {
    return NewBookingRoomMapResponse(
      data: NewBookingRoomMapData.fromJson(json["data"]),
    );
  }
}

class NewBookingRoomMapData {
  final List<NewBookingRoomMapItem> roomMaps;
  final NewBookingPagination? pagination;

  NewBookingRoomMapData({required this.roomMaps, this.pagination});

  factory NewBookingRoomMapData.fromJson(Map<String, dynamic> json) {
    return NewBookingRoomMapData(
      roomMaps: (json["roomMaps"] as List)
          .map((e) => NewBookingRoomMapItem.fromJson(e))
          .toList(),
      pagination: json["pagination"] == null
          ? null
          : NewBookingPagination.fromJson(json["pagination"]),
    );
  }
}

class NewBookingRoomMapItem {
  final int bookRoomMapId;
  final int bookingId;
  final String bookingCode;
  final int roomTypeId;
  final String roomTypeName;
  final int? roomId;
  final DateTime checkInDate;
  final DateTime checkOutDate;
  final int bookingStatusId;
  final String? allocatedRoom;
  final String bookingStatus;
  final String? roomNo;
  final int noOfAdult;
  final int noOfChild;
  final int priority;
  final double basePrice;
  final double discountPercentage;
  final double discountPrice;
  final double totalPrice;
  final double totalPaid;
  final double grandTotal;
  final bool isAdditionalDiscountPercentage;
  final double additionalDiscountValue;
  final double paidwithProperty;
  final List<NewBookingTaxItem> taxes;
  final List<NewBookingAddOnDetail> addOnDetails;
  final List<NewBookingPackageDetail> packageDetails;
  final List<NewBookingServiceDetail> serviceDetails;
  final List<NewBookingRoomTypeImage> roomTypeImages;
  final List<NewBookingOrderDetail> orderDetails;
  final NewBookingCustomerDetail customerDetailDto;
  final NewBookingOverAllBookingDetails? overAllBookingDetails;
  final List<LaundryRequest> laundryRequest;

  NewBookingRoomMapItem({
    required this.bookRoomMapId,
    required this.bookingId,
    required this.bookingCode,
    required this.roomTypeId,
    required this.roomTypeName,
    this.roomId,
    required this.checkInDate,
    required this.checkOutDate,
    required this.bookingStatusId,
    this.allocatedRoom,
    required this.bookingStatus,
    this.roomNo,
    required this.noOfAdult,
    required this.noOfChild,
    required this.priority,
    required this.basePrice,
    required this.discountPercentage,
    required this.discountPrice,
    required this.totalPrice,
    required this.totalPaid,
    required this.grandTotal,
    required this.isAdditionalDiscountPercentage,
    required this.additionalDiscountValue,
    required this.paidwithProperty,
    required this.taxes,
    required this.addOnDetails,
    required this.packageDetails,
    required this.serviceDetails,
    required this.roomTypeImages,
    required this.orderDetails,
    required this.customerDetailDto,
    required this.overAllBookingDetails,
    required this.laundryRequest,
  });

  factory NewBookingRoomMapItem.fromJson(Map<String, dynamic> json) {
    return NewBookingRoomMapItem(
      bookRoomMapId: json["bookRoomMapId"],
      bookingId: json["bookingId"],
      bookingCode: json["bookingCode"],
      roomTypeId: json["roomTypeId"],
      roomTypeName: json["roomTypeName"],
      roomId: json["roomId"],
      checkInDate: DateTime.parse(json["checkInDate"]),
      checkOutDate: DateTime.parse(json["checkOutDate"]),
      bookingStatusId: json["bookingStatusId"],
      allocatedRoom: json["allocatedRoom"],
      bookingStatus: json["bookingStatus"],
      roomNo: json["roomNo"],
      noOfAdult: json["noOfAdult"],
      noOfChild: json["noOfChild"],
      priority: json["priority"],
      basePrice: (json["basePrice"] as num).toDouble(),
      discountPercentage: (json["discountPercentage"] as num).toDouble(),
      discountPrice: (json["discountPrice"] as num).toDouble(),
      totalPrice: (json["totalPrice"] as num).toDouble(),
      totalPaid: (json["totalPaid"] as num).toDouble(),
      grandTotal: (json["grandTotal"] as num).toDouble(),
      isAdditionalDiscountPercentage: json["isAdditionalDiscountPercentage"],
      additionalDiscountValue: (json["additionalDiscountValue"] ?? 0.0)
          .toDouble(),
      paidwithProperty: (json["paidwithProperty"] as num).toDouble(),
      taxes: (json["taxes"] as List)
          .map((t) => NewBookingTaxItem.fromJson(t))
          .toList(),
      addOnDetails: (json["addOnDetails"] as List)
          .map((a) => NewBookingAddOnDetail.fromJson(a))
          .toList(),
      packageDetails: (json["packageDetails"] as List)
          .map((p) => NewBookingPackageDetail.fromJson(p))
          .toList(),
      serviceDetails: (json["serviceDetails"] as List)
          .map((s) => NewBookingServiceDetail.fromJson(s))
          .toList(),
      roomTypeImages: (json["roomTypeImages"] as List)
          .map((i) => NewBookingRoomTypeImage.fromJson(i))
          .toList(),
      orderDetails: (json["orderDetails"] as List)
          .map((o) => NewBookingOrderDetail.fromJson(o))
          .toList(),
      customerDetailDto: NewBookingCustomerDetail.fromJson(
        json["customerDetailDto"],
      ),
      overAllBookingDetails: NewBookingOverAllBookingDetails.fromJson(
        json["overAllBookingDetails"],
      ),
      laundryRequest: json["laundryRequest"] == null
          ? []
          : (json["laundryRequest"] as List)
                .map((i) => LaundryRequest.fromJson(i))
                .toList(),
    );
  }
}

class NewBookingPaymentDetail {
  final int paymentId;
  final int referenceId;
  final int? bankAccountId;
  final String? referenceType;
  final double paidAmount;
  final String? paymentType;
  final DateTime paymentDate;

  NewBookingPaymentDetail({
    required this.paymentId,
    required this.referenceId,
    this.bankAccountId,
    this.referenceType,
    required this.paidAmount,
    this.paymentType,
    required this.paymentDate,
  });

  factory NewBookingPaymentDetail.fromJson(Map<String, dynamic> json) {
    return NewBookingPaymentDetail(
      paymentId: json["paymentId"],
      referenceId: json["referenceId"],
      bankAccountId: json["accountId"],
      referenceType: json["referenceType"],
      paidAmount: (json["paidamount"] as num).toDouble(),
      paymentType: json["paymentType"],
      paymentDate: DateTime.parse(json["paymentDate"]),
    );
  }
}

class NewBookingTaxItem {
  final int taxId;
  final String taxName;
  final double taxPercentage;
  final double taxAmount;

  NewBookingTaxItem({
    required this.taxId,
    required this.taxName,
    required this.taxPercentage,
    required this.taxAmount,
  });

  factory NewBookingTaxItem.fromJson(Map<String, dynamic> json) {
    return NewBookingTaxItem(
      taxId: json["taxId"],
      taxName: json["taxName"],
      taxPercentage: (json["taxPercentage"] as num).toDouble(),
      taxAmount: (json["taxAmount"] as num).toDouble(),
    );
  }
}

class NewBookingAddOnDetail {
  final int bookingAddOnMapId;
  final int addOnId;
  final String addOnName;
  final double basedPrice;
  final double totalPrice;
  final List<NewBookingTaxItem> taxes;

  NewBookingAddOnDetail({
    required this.bookingAddOnMapId,
    required this.addOnId,
    required this.addOnName,
    required this.basedPrice,
    required this.totalPrice,
    required this.taxes,
  });

  factory NewBookingAddOnDetail.fromJson(Map<String, dynamic> json) {
    return NewBookingAddOnDetail(
      bookingAddOnMapId: json["bookingAddOnMapId"],
      addOnId: json["addOnId"],
      addOnName: json["addOnName"],
      basedPrice: (json["basedPrice"] as num).toDouble(),
      totalPrice: (json["totalPrice"] as num).toDouble(),
      taxes: (json["taxes"] as List)
          .map((t) => NewBookingTaxItem.fromJson(t))
          .toList(),
    );
  }
}

class NewBookingPackageDetail {
  final int bookingPackageMapId;
  final int packageId;
  final String packageName;
  final int noOfDays;
  final int totalNoOfPerson;
  final double basePrice;
  final double discountPercentage;
  final double discountPrice;
  final double totalPrice;
  final List<NewBookingTaxItem> taxes;
  final List<dynamic> images;

  NewBookingPackageDetail({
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

  factory NewBookingPackageDetail.fromJson(Map<String, dynamic> json) {
    return NewBookingPackageDetail(
      bookingPackageMapId: json["bookingPackageMapId"],
      packageId: json["packageId"],
      packageName: json["packageName"],
      noOfDays: json["noOfDays"],
      totalNoOfPerson: json["totalNoOfPerson"],
      basePrice: (json["basePrice"] as num).toDouble(),
      discountPercentage: (json["discountPercentage"] as num).toDouble(),
      discountPrice: (json["discountPrice"] as num).toDouble(),
      totalPrice: (json["totalPrice"] as num).toDouble(),
      taxes: (json["taxes"] as List)
          .map((t) => NewBookingTaxItem.fromJson(t))
          .toList(),
      images: json["images"] ?? [],
    );
  }
}

class NewBookingServiceDetail {
  final int bookingServiceMapId;
  final int serviceId;
  final String serviceName;
  final int quantity;
  final double basePrice;
  final double totalPrice;
  final List<NewBookingTaxItem> serviceTaxDetails;

  NewBookingServiceDetail({
    required this.bookingServiceMapId,
    required this.serviceId,
    required this.serviceName,
    required this.quantity,
    required this.basePrice,
    required this.totalPrice,
    required this.serviceTaxDetails,
  });

  factory NewBookingServiceDetail.fromJson(Map<String, dynamic> json) {
    return NewBookingServiceDetail(
      bookingServiceMapId: json["bookingServiceMapId"],
      serviceId: json["serviceId"],
      serviceName: json["serviceName"],
      quantity: json["quantity"],
      basePrice: (json["basePrice"] as num).toDouble(),
      totalPrice: (json["totalPrice"] as num).toDouble(),
      serviceTaxDetails: (json["serviceTaxDetails"] as List)
          .map((t) => NewBookingTaxItem.fromJson(t))
          .toList(),
    );
  }
}

class NewBookingRoomTypeImage {
  final int imageId;
  final String imagePath;

  NewBookingRoomTypeImage({required this.imageId, required this.imagePath});

  factory NewBookingRoomTypeImage.fromJson(Map<String, dynamic> json) {
    return NewBookingRoomTypeImage(
      imageId: json["imageId"],
      imagePath: json["imagePath"],
    );
  }
}

class NewBookingOrderDetail {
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
  final List<NewBookingFoodDetail> foodDetails;

  NewBookingOrderDetail({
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

  factory NewBookingOrderDetail.fromJson(Map<String, dynamic> json) {
    return NewBookingOrderDetail(
      orderId: json["orderId"],
      orderNo: json["orderNo"],
      guestName: json["guestName"],
      branchId: json["branchId"],
      restaurantId: json["restaurantId"],
      bookRoomMapId: json["bookRoomMapId"],
      branchName: json["branchName"],
      restaurantName: json["restaurantName"],
      phone: json["phone"],
      tableNo: json["tableNo"] ?? "",
      roomNo: json["roomNo"] ?? "",
      orderSource: json["orderSource"],
      specialInstructions: json["specialInstructions"] ?? "",
      subTotal: (json["subTotal"] as num).toDouble(),
      totalPrice: (json["totalPrice"] as num).toDouble(),
      createdDate: DateTime.parse(json["createdDate"]),
      orderStatusId: json["orderStatusId"],
      orderStatusName: json["orderStatusName"],
      foodDetails: (json["foodDetails"] as List)
          .map((f) => NewBookingFoodDetail.fromJson(f))
          .toList(),
    );
  }
}

class NewBookingFoodDetail {
  final int foodId;
  final String foodName;
  final String foodImage;
  final int quantity;
  final double price;
  final double discountedPrice;
  final double discountPercentage;
  final List<NewBookingTaxItem> taxes;

  NewBookingFoodDetail({
    required this.foodId,
    required this.foodName,
    required this.foodImage,
    required this.quantity,
    required this.price,
    required this.discountedPrice,
    required this.discountPercentage,
    required this.taxes,
  });

  factory NewBookingFoodDetail.fromJson(Map<String, dynamic> json) {
    return NewBookingFoodDetail(
      foodId: json["foodId"],
      foodName: json["foodName"],
      foodImage: json["foodImage"] ?? "",
      quantity: json["quantity"],
      price: (json["price"] as num).toDouble(),
      discountedPrice: (json["discountedPrice"] as num).toDouble(),
      discountPercentage: (json["discountPercentage"] as num).toDouble(),
      taxes: (json["taxes"] as List)
          .map((t) => NewBookingTaxItem.fromJson(t))
          .toList(),
    );
  }
}

class NewBookingCustomerDetail {
  final int guestDetailId;
  final int customerId;
  final String customerName;
  final String? name;
  final String email;
  final String? gender;
  final int? mobile;
  final String? dateOfBirth;
  final String? country;
  final String? state;
  final String? city;
  final String address;
  final String guestSignature;
  final String? specialRequest;
  final bool primaryGuest;
  final List<NewBookingGuestDocument> documents;

  NewBookingCustomerDetail({
    required this.guestDetailId,
    required this.customerId,
    required this.customerName,
    required this.name,
    required this.email,
    required this.gender,
    this.mobile,
    required this.dateOfBirth,
    required this.country,
    required this.state,
    required this.city,
    required this.address,
    required this.guestSignature,
    required this.specialRequest,
    required this.primaryGuest,
    required this.documents,
  });

  factory NewBookingCustomerDetail.fromJson(Map<String, dynamic> json) {
    return NewBookingCustomerDetail(
      guestDetailId: json["guestDetailId"],
      customerId: json["customerId"],
      customerName: json["customerName"],
      name: json["name"],
      email: json["email"],
      gender: json["gender"],
      mobile: json["mobile"],
      dateOfBirth: json["dateOfBirth"],
      country: json["country"],
      state: json["state"],
      city: json["city"],
      address: json["address"] ?? "",
      guestSignature: json["guestSignature"] ?? "",
      specialRequest: json["specialRequest"],
      primaryGuest: json["primaryGuest"],
      documents: (json["documents"] as List)
          .map((d) => NewBookingGuestDocument.fromJson(d))
          .toList(),
    );
  }
}

class NewBookingGuestDocument {
  final int documentId;
  final String documentType;
  final String documentUrl;
  final String? size;
  final String idNumber;

  NewBookingGuestDocument({
    required this.documentId,
    required this.documentType,
    required this.documentUrl,
    required this.size,
    required this.idNumber,
  });

  factory NewBookingGuestDocument.fromJson(Map<String, dynamic> json) {
    return NewBookingGuestDocument(
      documentId: json["documentId"],
      documentType: json["documentType"],
      documentUrl: json["documentUrl"],
      size: json["size"],
      idNumber: json["idNumber"] ?? "",
    );
  }
}

class NewBookingPagination {
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  NewBookingPagination({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory NewBookingPagination.fromJson(Map<String, dynamic> json) {
    return NewBookingPagination(
      total: json['total'] ?? 0,
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 20,
      totalPages: json['totalPages'] ?? 1,
    );
  }
}

class NewBookingOverAllBookingDetails {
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
  final bool isOtaBooking;

  final List<NewBookingPaymentDetail> paymentDetails;

  NewBookingOverAllBookingDetails({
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
    required this.isOtaBooking,
  });

  factory NewBookingOverAllBookingDetails.fromJson(Map<String, dynamic> json) {
    return NewBookingOverAllBookingDetails(
      bookingId: json["bookingId"],
      branchId: json["branchId"],
      branchName: json["branchName"],
      checkInDate: DateTime.parse(json["checkInDate"]),
      checkOutDate: DateTime.parse(json["checkOutDate"]),
      agentId: json["agentId"],
      agentName: json["agentName"],
      adultCount: json["adultCount"],
      childCount: json["childCount"],
      noOfDays: json["noOfDays"],
      totalNoOfRoom: json["totalNoOfRoom"],
      bookingStatusId: json["bookingStatusId"],
      bookingStatus: json["bookingStatus"],
      source: json["source"] ?? "",
      gstNo: json["gstNo"] ?? "",
      bookedBy: json["bookedBy"] ?? "",
      paymentType: json["paymentType"] ?? "",
      paymentStatus: json["paymentStatus"],
      billTo: json["billTo"],
      specialRequest: json["specialRequest"],
      subTotal: (json["subTotal"] as num).toDouble(),
      isDiscountPercentage: json["isDiscountPercentage"] ?? false,
      isVipGuest: json["isVipGuest"] ?? false,
      discount: (json["discount"] as num).toDouble(),
      grandTotal: (json["grandTotal"] as num).toDouble(),
      totalPaidAmount: (json["totalPaidAmount"] as num).toDouble(),
      bookedDate: DateTime.parse(json["bookedDate"]),
      paymentDetails: (json["paymentDetails"] as List)
          .map((p) => NewBookingPaymentDetail.fromJson(p))
          .toList(),
      isOtaBooking: json["isOtaBooking"] ?? false,
    );
  }
}

class LaundryRequest {
  final int? laundryRequestId;
  final String? requestNo;
  final int? branchId;
  final String? branchName;
  final DateTime? date;
  final DateTime? expectedDeliveryDate;
  final int? bookingRoomMapId;
  final int? roomId;
  final String? roomNo;
  final String? guestName;
  final int? contactNo;
  final String? remarks;
  final List<LaundryProduct>? laundryProducts;

  LaundryRequest({
    this.laundryRequestId,
    this.requestNo,
    this.branchId,
    this.branchName,
    this.date,
    this.expectedDeliveryDate,
    this.bookingRoomMapId,
    this.roomId,
    this.roomNo,
    this.guestName,
    this.contactNo,
    this.remarks,
    this.laundryProducts,
  });

  factory LaundryRequest.fromJson(Map<String, dynamic> json) {
    return LaundryRequest(
      laundryRequestId: json['laundryRequestId'] as int?,
      requestNo: json['requestNo'] as String?,
      branchId: json['branchId'] as int?,
      branchName: json['branchName'] as String?,
      date: json['date'] != null
          ? DateTime.tryParse(json['date'] as String)
          : null,
      expectedDeliveryDate: json['expectedDeliveryDate'] != null
          ? DateTime.tryParse(json['expectedDeliveryDate'] as String)
          : null,
      bookingRoomMapId: json['bookingRoomMapId'] as int?,
      roomId: json['roomId'] as int?,
      roomNo: json['roomNo'] as String?,
      guestName: json['guestName'] as String?,
      contactNo: json['contactNo'] as int?,
      remarks: json['remarks'] as String?,
      laundryProducts: json['laundryProducts'] != null
          ? List<LaundryProduct>.from(
              (json['laundryProducts'] as List).map(
                (x) => LaundryProduct.fromJson(x),
              ),
            )
          : null,
    );
  }
}

class LaundryProduct {
  final String? productName;
  final String? productImage;
  final String? serviceName;
  final double? totalPrice;
  final int? laundryRequestProductId;
  final int? productId;
  final int? serviceId;
  final double? basePrice;
  final int? quantity;

  LaundryProduct({
    this.productName,
    this.productImage,
    this.serviceName,
    this.totalPrice,
    this.laundryRequestProductId,
    this.productId,
    this.serviceId,
    this.basePrice,
    this.quantity,
  });

  factory LaundryProduct.fromJson(Map<String, dynamic> json) {
    return LaundryProduct(
      productName: json['productName'] as String?,
      productImage: json['productImage'] as String?,
      serviceName: json['serviceName'] as String?,
      totalPrice: (json['totalPrice'] as num?)?.toDouble(),
      laundryRequestProductId: json['laundryRequestProductId'] as int?,
      productId: json['productId'] as int?,
      serviceId: json['serviceId'] as int?,
      basePrice: (json['basePrice'] as num?)?.toDouble(),
      quantity: json['quantity'] as int?,
    );
  }
}
