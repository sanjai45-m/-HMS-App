class BookingsReportModel {
  final BookingsReportModelData data;

  BookingsReportModel({required this.data});

  factory BookingsReportModel.fromJson(Map<String, dynamic> json) {
    return BookingsReportModel(
      data: BookingsReportModelData.fromJson(json["data"]),
    );
  }
}

class BookingsReportModelData {
  final List<BookingsReportModelItem> roomMaps;
  final BookingsReportModelPagination? pagination;

  BookingsReportModelData({required this.roomMaps,  this.pagination});

  factory BookingsReportModelData.fromJson(Map<String, dynamic> json) {
    return BookingsReportModelData(
      roomMaps: (json["bookingReport"] as List)
          .map((e) => BookingsReportModelItem.fromJson(e))
          .toList(),
      pagination: json["pagination"] == null
          ? null
          : BookingsReportModelPagination.fromJson(json["pagination"]),
    );
  }
}

class BookingsReportModelItem {
  final int bookRoomMapId;
  final int bookingId;
  final String bookingCode;
  final int roomTypeId;
  final String roomTypeName;
  final int? roomId;
  final DateTime checkInDate;
  final DateTime checkOutDate;
  final int bookingStatusId;
  final String bookingStatus;
  final DateTime? cancelledDate;
  final String? reason;
  final String? roomNo;
  final int noOfAdult;
  final int noOfChild;
  final int noOfDays;
  final int priority;
  final double basePrice;
  final double discountPercentage;
  final double discountPrice;
  final double totalPrice;
  final double totalPaid;
  final double grandTotal;
  final bool isAdditionalDiscountPercentage;
  final double additionalDiscountValue;
  final List<BookingsReportModelTaxItem> taxes;
  final List<BookingsReportModelAddOnDetail> addOnDetails;
  final List<BookingsReportModelPackageDetail> packageDetails;
  final List<BookingsReportModelServiceDetail> serviceDetails;
  final List<BookingsReportModelRoomTypeImage> roomTypeImages;
  final List<BookingsReportModelOrderDetail> orderDetails;
  final BookingsReportModelCustomerDetail customerDetailDto;
  final BookingsReportModelOverAllBookingDetails? overAllBookingDetails;

  BookingsReportModelItem({
    required this.bookRoomMapId,
    required this.bookingId,
    required this.bookingCode,
    required this.roomTypeId,
    required this.roomTypeName,
    this.roomId,
    required this.checkInDate,
    required this.checkOutDate,
    required this.bookingStatusId,
    required this.bookingStatus,
     this.cancelledDate,
     this.reason,
    this.roomNo,
    required this.noOfAdult,
    required this.noOfChild,
    required this.noOfDays,
    required this.priority,
    required this.basePrice,
    required this.discountPercentage,
    required this.discountPrice,
    required this.totalPrice,
    required this.totalPaid,
    required this.grandTotal,
    required this.isAdditionalDiscountPercentage,
    required this.additionalDiscountValue,
    required this.taxes,
    required this.addOnDetails,
    required this.packageDetails,
    required this.serviceDetails,
    required this.roomTypeImages,
    required this.orderDetails,
    required this.customerDetailDto,
    required this.overAllBookingDetails,
  });

  factory BookingsReportModelItem.fromJson(Map<String, dynamic> json) {
    return BookingsReportModelItem(
      bookRoomMapId: json["bookRoomMapId"],
      bookingId: json["bookingId"],
      bookingCode: json["bookingCode"],
      roomTypeId: json["roomTypeId"],
      roomTypeName: json["roomTypeName"],
      roomId: json["roomId"],
      checkInDate: DateTime.parse(json["checkInDate"]),
      checkOutDate: DateTime.parse(json["checkOutDate"]),
      bookingStatusId: json["bookingStatusId"],
      bookingStatus: json["bookingStatus"],
      cancelledDate: json["cancelledDate"] == null
          ? null
          : DateTime.parse(json["cancelledDate"]),
      reason: json["reason"],
      roomNo: json["roomNo"] ,
      noOfAdult: json["noOfAdult"],
      noOfChild: json["noOfChild"],
      noOfDays: json["noOfDays"],
      priority: json["priority"],
      basePrice: (json["basePrice"] as num).toDouble(),
      discountPercentage: (json["discountPercentage"] as num).toDouble(),
      discountPrice: (json["discountPrice"] as num).toDouble(),
      totalPrice: (json["totalPrice"] as num).toDouble(),
      totalPaid: (json["totalPaid"] as num).toDouble(),
      grandTotal: (json["grandTotal"] as num).toDouble(),
      isAdditionalDiscountPercentage: json["isAdditionalDiscountPercentage"],
      additionalDiscountValue: (json["additionalDiscountValue"] ?? 0.0).toDouble(),
      taxes: (json["taxes"] as List)
          .map((t) => BookingsReportModelTaxItem.fromJson(t))
          .toList(),
      addOnDetails: (json["addOnDetails"] as List)
          .map((a) => BookingsReportModelAddOnDetail.fromJson(a))
          .toList(),
      packageDetails: (json["packageDetails"] as List)
          .map((p) => BookingsReportModelPackageDetail.fromJson(p))
          .toList(),
      serviceDetails: (json["serviceDetails"] as List)
          .map((s) => BookingsReportModelServiceDetail.fromJson(s))
          .toList(),
      roomTypeImages: (json["roomTypeImages"] as List)
          .map((i) => BookingsReportModelRoomTypeImage.fromJson(i))
          .toList(),
      orderDetails: (json["orderDetails"] as List)
          .map((o) => BookingsReportModelOrderDetail.fromJson(o))
          .toList(),
      customerDetailDto: BookingsReportModelCustomerDetail.fromJson(json["customerDetailDto"]),
      overAllBookingDetails: BookingsReportModelOverAllBookingDetails.fromJson(json["overAllBookingDetails"]),
    );
  }
}

class BookingsReportModelOverAllBookingDetails {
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

  final List<BookingsReportModelPaymentDetail> paymentDetails;

  BookingsReportModelOverAllBookingDetails({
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
  });

  factory BookingsReportModelOverAllBookingDetails.fromJson(
      Map<String, dynamic> json) {
    return BookingsReportModelOverAllBookingDetails(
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
          .map((p) => BookingsReportModelPaymentDetail.fromJson(p))
          .toList(),
    );
  }
}

class BookingsReportModelPaymentDetail {
  final int paymentId;
  final int referenceId;
  final String referenceType;
  final double paidAmount;
  final String paymentType;
  final DateTime paymentDate;

  BookingsReportModelPaymentDetail({
    required this.paymentId,
    required this.referenceId,
    required this.referenceType,
    required this.paidAmount,
    required this.paymentType,
    required this.paymentDate,
  });

  factory BookingsReportModelPaymentDetail.fromJson(Map<String, dynamic> json) {
    return BookingsReportModelPaymentDetail(
      paymentId: json["paymentId"],
      referenceId: json["referenceId"],
      referenceType: json["referenceType"],
      paidAmount: (json["paidamount"] as num).toDouble(),
      paymentType: json["paymentType"],
      paymentDate: DateTime.parse(json["paymentDate"]),
    );
  }
}

class BookingsReportModelTaxItem {
  final int taxId;
  final String taxName;
  final double taxPercentage;
  final double taxAmount;

  BookingsReportModelTaxItem({
    required this.taxId,
    required this.taxName,
    required this.taxPercentage,
    required this.taxAmount,
  });

  factory BookingsReportModelTaxItem.fromJson(Map<String, dynamic> json) {
    return BookingsReportModelTaxItem(
      taxId: json["taxId"],
      taxName: json["taxName"],
      taxPercentage: (json["taxPercentage"] as num).toDouble(),
      taxAmount: (json["taxAmount"] as num).toDouble(),
    );
  }
}

class BookingsReportModelAddOnDetail {
  final int bookingAddOnMapId;
  final int addOnId;
  final String addOnName;
  final double basedPrice;
  final double totalPrice;
  final List<BookingsReportModelTaxItem> taxes;

  BookingsReportModelAddOnDetail({
    required this.bookingAddOnMapId,
    required this.addOnId,
    required this.addOnName,
    required this.basedPrice,
    required this.totalPrice,
    required this.taxes,
  });

  factory BookingsReportModelAddOnDetail.fromJson(Map<String, dynamic> json) {
    return BookingsReportModelAddOnDetail(
      bookingAddOnMapId: json["bookingAddOnMapId"],
      addOnId: json["addOnId"],
      addOnName: json["addOnName"],
      basedPrice: (json["basedPrice"] as num).toDouble(),
      totalPrice: (json["totalPrice"] as num).toDouble(),
      taxes: (json["taxes"] as List)
          .map((t) => BookingsReportModelTaxItem.fromJson(t))
          .toList(),
    );
  }
}

class BookingsReportModelPackageDetail {
  final int bookingPackageMapId;
  final int packageId;
  final String packageName;
  final int noOfDays;
  final int totalNoOfPerson;
  final double basePrice;
  final double discountPercentage;
  final double discountPrice;
  final double totalPrice;
  final List<BookingsReportModelTaxItem> taxes;
  final List<dynamic> images;

  BookingsReportModelPackageDetail({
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

  factory BookingsReportModelPackageDetail.fromJson(Map<String, dynamic> json) {
    return BookingsReportModelPackageDetail(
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
          .map((t) => BookingsReportModelTaxItem.fromJson(t))
          .toList(),
      images: json["images"] ?? [],
    );
  }
}

class BookingsReportModelServiceDetail {
  final int bookingServiceMapId;
  final int serviceId;
  final String serviceName;
  final int quantity;
  final double basePrice;
  final double totalPrice;
  final List<BookingsReportModelTaxItem> serviceTaxDetails;

  BookingsReportModelServiceDetail({
    required this.bookingServiceMapId,
    required this.serviceId,
    required this.serviceName,
    required this.quantity,
    required this.basePrice,
    required this.totalPrice,
    required this.serviceTaxDetails,
  });

  factory BookingsReportModelServiceDetail.fromJson(Map<String, dynamic> json) {
    return BookingsReportModelServiceDetail(
      bookingServiceMapId: json["bookingServiceMapId"],
      serviceId: json["serviceId"],
      serviceName: json["serviceName"],
      quantity: json["quantity"],
      basePrice: (json["basePrice"] as num).toDouble(),
      totalPrice: (json["totalPrice"] as num).toDouble(),
      serviceTaxDetails: (json["serviceTaxDetails"] as List)
          .map((t) => BookingsReportModelTaxItem.fromJson(t))
          .toList(),
    );
  }
}

class BookingsReportModelRoomTypeImage {
  final int imageId;
  final String imagePath;

  BookingsReportModelRoomTypeImage({
    required this.imageId,
    required this.imagePath,
  });

  factory BookingsReportModelRoomTypeImage.fromJson(Map<String, dynamic> json) {
    return BookingsReportModelRoomTypeImage(
      imageId: json["imageId"],
      imagePath: json["imagePath"],
    );
  }
}

class BookingsReportModelOrderDetail {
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
  final List<BookingsReportModelFoodDetail> foodDetails;

  BookingsReportModelOrderDetail({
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

  factory BookingsReportModelOrderDetail.fromJson(Map<String, dynamic> json) {
    return BookingsReportModelOrderDetail(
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
          .map((f) => BookingsReportModelFoodDetail.fromJson(f))
          .toList(),
    );
  }
}

class BookingsReportModelFoodDetail {
  final int foodId;
  final String foodName;
  final String foodImage;
  final int quantity;
  final double price;
  final double discountedPrice;
  final double discountPercentage;
  final List<BookingsReportModelTaxItem> taxes;

  BookingsReportModelFoodDetail({
    required this.foodId,
    required this.foodName,
    required this.foodImage,
    required this.quantity,
    required this.price,
    required this.discountedPrice,
    required this.discountPercentage,
    required this.taxes,
  });

  factory BookingsReportModelFoodDetail.fromJson(Map<String, dynamic> json) {
    return BookingsReportModelFoodDetail(
      foodId: json["foodId"],
      foodName: json["foodName"],
      foodImage: json["foodImage"] ?? "",
      quantity: json["quantity"],
      price: (json["price"] as num).toDouble(),
      discountedPrice: (json["discountedPrice"] as num).toDouble(),
      discountPercentage: (json["discountPercentage"] as num).toDouble(),
      taxes: (json["taxes"] as List)
          .map((t) => BookingsReportModelTaxItem.fromJson(t))
          .toList(),
    );
  }
}

class BookingsReportModelCustomerDetail {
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
  final List<BookingsReportModelGuestDocument> documents;

  BookingsReportModelCustomerDetail({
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

  factory BookingsReportModelCustomerDetail.fromJson(Map<String, dynamic> json) {
    return BookingsReportModelCustomerDetail(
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
          .map((d) => BookingsReportModelGuestDocument.fromJson(d))
          .toList(),
    );
  }
}

class BookingsReportModelGuestDocument {
  final int documentId;
  final String documentType;
  final String documentUrl;
  final String? size;
  final String idNumber;

  BookingsReportModelGuestDocument({
    required this.documentId,
    required this.documentType,
    required this.documentUrl,
    required this.size,
    required this.idNumber,
  });

  factory BookingsReportModelGuestDocument.fromJson(Map<String, dynamic> json) {
    return BookingsReportModelGuestDocument(
      documentId: json["documentId"],
      documentType: json["documentType"],
      documentUrl: json["documentUrl"],
      size: json["size"],
      idNumber: json["idNumber"] ?? "",
    );
  }
}

class BookingsReportModelPagination {
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  BookingsReportModelPagination({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory BookingsReportModelPagination.fromJson(Map<String, dynamic> json) {
    return BookingsReportModelPagination(
      total: json['total'] ?? 0,
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 20,
      totalPages: json['totalPages'] ?? 1,
    );
  }
}