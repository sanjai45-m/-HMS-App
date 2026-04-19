class OwnerDashboardModel {
  final OwnerDashboardDetailsModel details;

  OwnerDashboardModel({required this.details});

  factory OwnerDashboardModel.fromJson(Map<String, dynamic> json) {
    return OwnerDashboardModel(
      details: OwnerDashboardDetailsModel.fromJson(json['details']),
    );
  }
}

class OwnerDashboardDetailsModel {
  final OwnerDashboardReservationConsolidation reservationConsolidation;

  OwnerDashboardDetailsModel({required this.reservationConsolidation,});

  factory OwnerDashboardDetailsModel.fromJson(Map<String, dynamic> json) {
    return OwnerDashboardDetailsModel(
      reservationConsolidation:  OwnerDashboardReservationConsolidation.fromJson(json['reservationConsolidation']),
    );
  }
}

class OwnerDashboardReservationConsolidation {
  final List<OwnerDashboardDepartureBooking> todaysDepartures;
  final List<OwnerDashboardArrivalBooking> todaysArrival;
  final List<OwnerDashboardReservation> nextSixDaysArrivals;

  OwnerDashboardReservationConsolidation({
    required this.todaysDepartures,
    required this.todaysArrival,
    required this.nextSixDaysArrivals,
  });

  factory OwnerDashboardReservationConsolidation.fromJson(Map<String, dynamic> json) {
    return OwnerDashboardReservationConsolidation(
      todaysDepartures: json['todaysDepartures'] != null
          ? (json['todaysDepartures'] as List).map((e) => OwnerDashboardDepartureBooking.fromJson(e)).toList() : [],
      todaysArrival: json['todaysArrival'] != null
          ? (json['todaysArrival'] as List).map((e) => OwnerDashboardArrivalBooking.fromJson(e)).toList() : [],
      nextSixDaysArrivals: json['nextSixDaysArrivals'] != null
          ? (json['nextSixDaysArrivals'] as List).map((e) => OwnerDashboardReservation.fromJson(e)).toList() : [],
    );
  }
}

class OwnerDashboardReservation {
  final int arrivalCount;
  final String date;

  OwnerDashboardReservation({
    required this.arrivalCount,
    required this.date,
  });

  factory OwnerDashboardReservation.fromJson(Map<String, dynamic> json) {
    return OwnerDashboardReservation(
      arrivalCount: json['arrivalCount'] ?? 0,
      date: json['date'] ?? "",
    );
  }
}

class OwnerDashboardArrivalBooking {
  final int bookingId;
  final String bookingCode;
  final int branchId;
  final String branchName;
  final String checkInDate;
  final String checkOutDate;
  final int adultCount;
  final int childCount;
  final int noOfDays;
  final int totalNoOfRoom;
  final int bookingStatusId;
  final String bookingStatus;
  final String source;
  final String gstNo;
  final String bookedBy;
  final String? paymentType;
  final String paymentStatus;
  final String billTo;
  final String specialRequest;
  final double subTotal;
  final bool isDiscountPercentage;
  final double discount;
  final double grandTotal;
  final double totalPaidAmount;
  final String bookedDate;
  final List<OwnerDashboardArrivalRoomDetail> roomDetails;
  final List<OwnerDashboardArrivalCustomerDetail> customerDetails;
  final List<OwnerDashboardArrivalPaymentDetail> paymentDetails;

  OwnerDashboardArrivalBooking({
    required this.bookingId,
    required this.bookingCode,
    required this.branchId,
    required this.branchName,
    required this.checkInDate,
    required this.checkOutDate,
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
    required this.discount,
    required this.grandTotal,
    required this.totalPaidAmount,
    required this.bookedDate,
    required this.roomDetails,
    required this.customerDetails,
    required this.paymentDetails,
  });

  factory OwnerDashboardArrivalBooking.fromJson(Map<String, dynamic> json) {
    return OwnerDashboardArrivalBooking(
      bookingId: json['bookingId'] ?? 0,
      bookingCode: json['bookingCode'] ?? "",
      branchId: json['branchId'] ?? 0,
      branchName: json['branchName'] ?? "",
      checkInDate: json['checkInDate'] ?? "",
      checkOutDate: json['checkOutDate'] ?? "",
      adultCount: json['adultCount'] ?? 0,
      childCount: json['childCount'] ?? 0,
      noOfDays: json['noOfDays'] ?? 0,
      totalNoOfRoom: json['totalNoOfRoom'] ?? 0,
      bookingStatusId: json['bookingStatusId'] ?? 0,
      bookingStatus: json['bookingStatus'] ?? "",
      source: json['source'] ?? "",
      gstNo: json['gstNo'] ?? "",
      bookedBy: json['bookedBy'] ?? "",
      paymentType: json['paymentType'],
      paymentStatus: json['paymentStatus'] ?? "",
      billTo: json['billTo'] ?? "",
      specialRequest: json['specialRequest'] ?? "",
      subTotal: (json['subTotal'] ?? 0).toDouble(),
      isDiscountPercentage: json['isDiscountPercentage'] ?? false,
      discount: (json['discount'] ?? 0).toDouble(),
      grandTotal: (json['grandTotal'] ?? 0).toDouble(),
      totalPaidAmount: (json['totalPaidAmount'] ?? 0).toDouble(),
      bookedDate: json['bookedDate'] ?? "",
      roomDetails: json['roomDetails'] != null
          ? (json['roomDetails'] as List)
          .map((e) => OwnerDashboardArrivalRoomDetail.fromJson(e))
          .toList()
          : [],
      customerDetails: json['customerDetails'] != null
          ? (json['customerDetails'] as List)
          .map((e) => OwnerDashboardArrivalCustomerDetail.fromJson(e))
          .toList()
          : [],
      paymentDetails: json['paymentDetails'] != null
          ? (json['paymentDetails'] as List)
          .map((e) => OwnerDashboardArrivalPaymentDetail.fromJson(e))
          .toList()
          : [],
    );
  }
}

class OwnerDashboardArrivalRoomDetail {
  final int bookRoomMapId;
  final int roomTypeId;
  final String roomTypeName;
  final int roomId;
  final String checkInDate;
  final String checkOutDate;
  final int bookingStatusId;
  final String bookingStatus;
  final String roomNo;
  final int noOfAdult;
  final int noOfChild;
  final double basePrice;
  final double discountPercentage;
  final double discountPrice;
  final double totalPrice;
  final List<OwnerDashboardArrivalTaxDetail> taxes;
  final List<dynamic> addOnDetails;
  final List<dynamic> packageDetails;
  final List<dynamic> serviceDetails;
  final List<OwnerDashboardArrivalRoomTypeImage> roomTypeImages;
  final List<dynamic> orderDetails;

  OwnerDashboardArrivalRoomDetail({
    required this.bookRoomMapId,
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
    required this.basePrice,
    required this.discountPercentage,
    required this.discountPrice,
    required this.totalPrice,
    required this.taxes,
    required this.addOnDetails,
    required this.packageDetails,
    required this.serviceDetails,
    required this.roomTypeImages,
    required this.orderDetails,
  });

  factory OwnerDashboardArrivalRoomDetail.fromJson(Map<String, dynamic> json) {
    return OwnerDashboardArrivalRoomDetail(
      bookRoomMapId: json['bookRoomMapId'] ?? 0,
      roomTypeId: json['roomTypeId'] ?? 0,
      roomTypeName: json['roomTypeName'] ?? "",
      roomId: json['roomId'] ?? 0,
      checkInDate: json['checkInDate'] ?? "",
      checkOutDate: json['checkOutDate'] ?? "",
      bookingStatusId: json['bookingStatusId'] ?? 0,
      bookingStatus: json['bookingStatus'] ?? "",
      roomNo: json['roomNo'] ?? "",
      noOfAdult: json['noOfAdult'] ?? 0,
      noOfChild: json['noOfChild'] ?? 0,
      basePrice: (json['basePrice'] ?? 0).toDouble(),
      discountPercentage: (json['discountPercentage'] ?? 0).toDouble(),
      discountPrice: (json['discountPrice'] ?? 0).toDouble(),
      totalPrice: (json['totalPrice'] ?? 0).toDouble(),
      taxes: (json['taxes'] as List)
          .map((e) => OwnerDashboardArrivalTaxDetail.fromJson(e))
          .toList(),
      addOnDetails: json['addOnDetails'] ?? [],
      packageDetails: json['packageDetails'] ?? [],
      serviceDetails: json['serviceDetails'] ?? [],
      roomTypeImages: (json['roomTypeImages'] as List)
          .map((e) => OwnerDashboardArrivalRoomTypeImage.fromJson(e)).toList(),
      orderDetails: json['orderDetails'] ?? [],
    );
  }
}

class OwnerDashboardArrivalTaxDetail {
  final int taxId;
  final String taxName;
  final double taxPercentage;
  final double taxAmount;

  OwnerDashboardArrivalTaxDetail({
    required this.taxId,
    required this.taxName,
    required this.taxPercentage,
    required this.taxAmount,
  });

  factory OwnerDashboardArrivalTaxDetail.fromJson(Map<String, dynamic> json) {
    return OwnerDashboardArrivalTaxDetail(
      taxId: json['taxId'] ?? 0,
      taxName: json['taxName'] ?? "",
      taxPercentage: (json['taxPercentage'] ?? 0).toDouble(),
      taxAmount: (json['taxAmount'] ?? 0).toDouble(),
    );
  }
}

class OwnerDashboardArrivalRoomTypeImage {
  final int imageId;
  final String imagePath;

  OwnerDashboardArrivalRoomTypeImage({
    required this.imageId,
    required this.imagePath,
  });

  factory OwnerDashboardArrivalRoomTypeImage.fromJson(Map<String, dynamic> json) {
    return OwnerDashboardArrivalRoomTypeImage(
      imageId: json['imageId'] ?? 0,
      imagePath: json['imagePath'] ?? "",
    );
  }
}

class OwnerDashboardArrivalCustomerDetail {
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
  final List<dynamic> documents;

  OwnerDashboardArrivalCustomerDetail({
    required this.guestDetailId,
    required this.customerId,
    required this.customerName,
    required this.name,
    required this.email,
    required this.gender,
    required this.mobile,
    required this.dateOfBirth,
    required this.country,
    required this.state,
    required this.city,
    required this.address,
    required this.specialRequest,
    required this.primaryGuest,
    required this.documents,
  });

  factory OwnerDashboardArrivalCustomerDetail.fromJson(Map<String, dynamic> json) {
    return OwnerDashboardArrivalCustomerDetail(
      guestDetailId: json['guestDetailId'] ?? 0,
      customerId: json['customerId'] ?? 0,
      customerName: json['customerName'] ?? "",
      name: json['name'] ?? "",
      email: json['email'] ?? "",
      gender: json['gender'] ?? "",
      mobile: json['mobile'] ?? 0,
      dateOfBirth: json['dateOfBirth'],
      country: json['country'] ?? "",
      state: json['state'] ?? "",
      city: json['city'] ?? "",
      address: json['address'] ?? "",
      specialRequest: json['specialRequest'],
      primaryGuest: json['primaryGuest'] ?? false,
      documents: json['documents'] ?? [],
    );
  }
}

class OwnerDashboardArrivalPaymentDetail {
  final int paymentId;
  final int referenceId;
  final String? referenceType;
  final double paidAmount;
  final String paymentType;
  final String paymentDate;

  OwnerDashboardArrivalPaymentDetail({
    required this.paymentId,
    required this.referenceId,
    required this.referenceType,
    required this.paidAmount,
    required this.paymentType,
    required this.paymentDate,
  });

  factory OwnerDashboardArrivalPaymentDetail.fromJson(Map<String, dynamic> json) {
    return OwnerDashboardArrivalPaymentDetail(
      paymentId: json['paymentId'] ?? 0,
      referenceId: json['referenceId'] ?? 0,
      referenceType: json['referenceType'],
      paidAmount: (json['paidamount'] ?? 0).toDouble(),
      paymentType: json['paymentType'] ?? "",
      paymentDate: json['paymentDate'] ?? "",
    );
  }
}


class OwnerDashboardDepartureBooking {
  final int bookingId;
  final String bookingCode;
  final int branchId;
  final String branchName;
  final String checkInDate;
  final String checkOutDate;
  final int adultCount;
  final int childCount;
  final int noOfDays;
  final int totalNoOfRoom;
  final int bookingStatusId;
  final String bookingStatus;
  final String source;
  final String gstNo;
  final String bookedBy;
  final String? paymentType;
  final String paymentStatus;
  final String billTo;
  final String specialRequest;
  final double subTotal;
  final bool isDiscountPercentage;
  final double discount;
  final double grandTotal;
  final double totalPaidAmount;
  final String bookedDate;
  final List<OwnerDashboardDepartureRoomDetail> roomDetails;
  final List<OwnerDashboardDepartureCustomerDetail> customerDetails;
  final List<OwnerDashboardDeparturePaymentDetail> paymentDetails;

  OwnerDashboardDepartureBooking({
    required this.bookingId,
    required this.bookingCode,
    required this.branchId,
    required this.branchName,
    required this.checkInDate,
    required this.checkOutDate,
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
    required this.discount,
    required this.grandTotal,
    required this.totalPaidAmount,
    required this.bookedDate,
    required this.roomDetails,
    required this.customerDetails,
    required this.paymentDetails,
  });

  factory OwnerDashboardDepartureBooking.fromJson(Map<String, dynamic> json) {
    return OwnerDashboardDepartureBooking(
      bookingId: json['bookingId'] ?? 0,
      bookingCode: json['bookingCode'] ?? "",
      branchId: json['branchId'] ?? 0,
      branchName: json['branchName'] ?? "",
      checkInDate: json['checkInDate'] ?? "",
      checkOutDate: json['checkOutDate'] ?? "",
      adultCount: json['adultCount'] ?? 0,
      childCount: json['childCount'] ?? 0,
      noOfDays: json['noOfDays'] ?? 0,
      totalNoOfRoom: json['totalNoOfRoom'] ?? 0,
      bookingStatusId: json['bookingStatusId'] ?? 0,
      bookingStatus: json['bookingStatus'] ?? "",
      source: json['source'] ?? "",
      gstNo: json['gstNo'] ?? "",
      bookedBy: json['bookedBy'] ?? "",
      paymentType: json['paymentType'],
      paymentStatus: json['paymentStatus'] ?? "",
      billTo: json['billTo'] ?? "",
      specialRequest: json['specialRequest'] ?? "",
      subTotal: (json['subTotal'] ?? 0).toDouble(),
      isDiscountPercentage: json['isDiscountPercentage'] ?? false,
      discount: (json['discount'] ?? 0).toDouble(),
      grandTotal: (json['grandTotal'] ?? 0).toDouble(),
      totalPaidAmount: (json['totalPaidAmount'] ?? 0).toDouble(),
      bookedDate: json['bookedDate'] ?? "",
      roomDetails: json['roomDetails'] != null
          ? (json['roomDetails'] as List)
          .map((e) => OwnerDashboardDepartureRoomDetail.fromJson(e))
          .toList()
          : [],
      customerDetails: json['customerDetails'] != null
          ? (json['customerDetails'] as List)
          .map((e) => OwnerDashboardDepartureCustomerDetail.fromJson(e))
          .toList()
          : [],
      paymentDetails: json['paymentDetails'] != null
          ? (json['paymentDetails'] as List)
          .map((e) => OwnerDashboardDeparturePaymentDetail.fromJson(e))
          .toList()
          : [],
    );
  }
}

class OwnerDashboardDepartureRoomDetail {
  final int bookRoomMapId;
  final int roomTypeId;
  final String roomTypeName;
  final int roomId;
  final String checkInDate;
  final String checkOutDate;
  final int bookingStatusId;
  final String bookingStatus;
  final String roomNo;
  final int noOfAdult;
  final int noOfChild;
  final double basePrice;
  final double discountPercentage;
  final double discountPrice;
  final double totalPrice;
  final List<OwnerDashboardDepartureTaxDetail> taxes;
  final List<dynamic> addOnDetails;
  final List<dynamic> packageDetails;
  final List<dynamic> serviceDetails;
  final List<OwnerDashboardDepartureRoomTypeImage> roomTypeImages;
  final List<dynamic> orderDetails;

  OwnerDashboardDepartureRoomDetail({
    required this.bookRoomMapId,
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
    required this.basePrice,
    required this.discountPercentage,
    required this.discountPrice,
    required this.totalPrice,
    required this.taxes,
    required this.addOnDetails,
    required this.packageDetails,
    required this.serviceDetails,
    required this.roomTypeImages,
    required this.orderDetails,
  });

  factory OwnerDashboardDepartureRoomDetail.fromJson(Map<String, dynamic> json) {
    return OwnerDashboardDepartureRoomDetail(
      bookRoomMapId: json['bookRoomMapId'] ?? 0,
      roomTypeId: json['roomTypeId'] ?? 0,
      roomTypeName: json['roomTypeName'] ?? "",
      roomId: json['roomId'] ?? 0,
      checkInDate: json['checkInDate'] ?? "",
      checkOutDate: json['checkOutDate'] ?? "",
      bookingStatusId: json['bookingStatusId'] ?? 0,
      bookingStatus: json['bookingStatus'] ?? "",
      roomNo: json['roomNo'] ?? "",
      noOfAdult: json['noOfAdult'] ?? 0,
      noOfChild: json['noOfChild'] ?? 0,
      basePrice: (json['basePrice'] ?? 0).toDouble(),
      discountPercentage: (json['discountPercentage'] ?? 0).toDouble(),
      discountPrice: (json['discountPrice'] ?? 0).toDouble(),
      totalPrice: (json['totalPrice'] ?? 0).toDouble(),
      taxes: (json['taxes'] as List)
          .map((e) => OwnerDashboardDepartureTaxDetail.fromJson(e))
          .toList(),
      addOnDetails: json['addOnDetails'] ?? [],
      packageDetails: json['packageDetails'] ?? [],
      serviceDetails: json['serviceDetails'] ?? [],
      roomTypeImages: (json['roomTypeImages'] as List)
          .map((e) => OwnerDashboardDepartureRoomTypeImage.fromJson(e)).toList(),
      orderDetails: json['orderDetails'] ?? [],
    );
  }
}

class OwnerDashboardDepartureTaxDetail {
  final int taxId;
  final String taxName;
  final double taxPercentage;
  final double taxAmount;

  OwnerDashboardDepartureTaxDetail({
    required this.taxId,
    required this.taxName,
    required this.taxPercentage,
    required this.taxAmount,
  });

  factory OwnerDashboardDepartureTaxDetail.fromJson(Map<String, dynamic> json) {
    return OwnerDashboardDepartureTaxDetail(
      taxId: json['taxId'] ?? 0,
      taxName: json['taxName'] ?? "",
      taxPercentage: (json['taxPercentage'] ?? 0).toDouble(),
      taxAmount: (json['taxAmount'] ?? 0).toDouble(),
    );
  }
}

class OwnerDashboardDepartureRoomTypeImage {
  final int imageId;
  final String imagePath;

  OwnerDashboardDepartureRoomTypeImage({
    required this.imageId,
    required this.imagePath,
  });

  factory OwnerDashboardDepartureRoomTypeImage.fromJson(Map<String, dynamic> json) {
    return OwnerDashboardDepartureRoomTypeImage(
      imageId: json['imageId'] ?? 0,
      imagePath: json['imagePath'] ?? "",
    );
  }
}

class OwnerDashboardDepartureCustomerDetail {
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
  final List<dynamic> documents;

  OwnerDashboardDepartureCustomerDetail({
    required this.guestDetailId,
    required this.customerId,
    required this.customerName,
    required this.name,
    required this.email,
    required this.gender,
    required this.mobile,
    required this.dateOfBirth,
    required this.country,
    required this.state,
    required this.city,
    required this.address,
    required this.specialRequest,
    required this.primaryGuest,
    required this.documents,
  });

  factory OwnerDashboardDepartureCustomerDetail.fromJson(Map<String, dynamic> json) {
    return OwnerDashboardDepartureCustomerDetail(
      guestDetailId: json['guestDetailId'] ?? 0,
      customerId: json['customerId'] ?? 0,
      customerName: json['customerName'] ?? "",
      name: json['name'] ?? "",
      email: json['email'] ?? "",
      gender: json['gender'] ?? "",
      mobile: json['mobile'] ?? 0,
      dateOfBirth: json['dateOfBirth'],
      country: json['country'] ?? "",
      state: json['state'] ?? "",
      city: json['city'] ?? "",
      address: json['address'] ?? "",
      specialRequest: json['specialRequest'],
      primaryGuest: json['primaryGuest'] ?? false,
      documents: json['documents'] ?? [],
    );
  }
}

class OwnerDashboardDeparturePaymentDetail {
  final int paymentId;
  final int referenceId;
  final String? referenceType;
  final double paidAmount;
  final String paymentType;
  final String paymentDate;

  OwnerDashboardDeparturePaymentDetail({
    required this.paymentId,
    required this.referenceId,
    required this.referenceType,
    required this.paidAmount,
    required this.paymentType,
    required this.paymentDate,
  });

  factory OwnerDashboardDeparturePaymentDetail.fromJson(Map<String, dynamic> json) {
    return OwnerDashboardDeparturePaymentDetail(
      paymentId: json['paymentId'] ?? 0,
      referenceId: json['referenceId'] ?? 0,
      referenceType: json['referenceType'],
      paidAmount: (json['paidamount'] ?? 0).toDouble(),
      paymentType: json['paymentType'] ?? "",
      paymentDate: json['paymentDate'] ?? "",
    );
  }
}

