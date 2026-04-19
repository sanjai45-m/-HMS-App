class FrontDeskDashboardModel {
  final FrontDeskDashboardDetails details;

  FrontDeskDashboardModel({required this.details});

  factory FrontDeskDashboardModel.fromJson(Map<String, dynamic> json) {
    return FrontDeskDashboardModel(
      details: FrontDeskDashboardDetails.fromJson(json['details']),
    );
  }
}

class FrontDeskDashboardDetails {
  final FrontOfficeDashboard? frontOfficeDashboard;
  final ReservationConsolidation? reservationConsolidation;

  FrontDeskDashboardDetails({
    this.frontOfficeDashboard,
    this.reservationConsolidation,
  });

  factory FrontDeskDashboardDetails.fromJson(Map<String, dynamic> json) {
    return FrontDeskDashboardDetails(
      frontOfficeDashboard: json['frontOfficeDashboard'] != null
          ? FrontOfficeDashboard.fromJson(json['frontOfficeDashboard'])
          : null,
      reservationConsolidation: json['reservationConsolidation'] != null
          ? ReservationConsolidation.fromJson(json['reservationConsolidation'])
          : null,
    );
  }
}

class FrontOfficeDashboard {
  final int todayBookings;
  final int todaysReservations;
  final int inHouseGuests;
  final int todayCheckOuts;
  final int completedCheckOuts;
  final int pendingCheckOut;
  final double totalCollectedAmount;
  final double totalPendingAmount;
  final int guestPending;
  final FrontOfficeDashboardStayDetails? stayDetails;

  FrontOfficeDashboard({
    required this.todayBookings,
    required this.todaysReservations,
    required this.inHouseGuests,
    required this.todayCheckOuts,
    required this.completedCheckOuts,
    required this.pendingCheckOut,
    required this.totalCollectedAmount,
    required this.totalPendingAmount,
    required this.guestPending,
    this.stayDetails,
  });

  factory FrontOfficeDashboard.fromJson(Map<String, dynamic> json) {
    return FrontOfficeDashboard(
      todayBookings: json['todayBookings'] ?? 0,
      todaysReservations: json['todaysReservations'] ?? 0,
      inHouseGuests: json['inHouseGuests'] ?? 0,
      todayCheckOuts: json['todayCheckOuts'] ?? 0,
      completedCheckOuts: json['completedCheckOuts'] ?? 0,
      pendingCheckOut: json['pendingCheckOut'] ?? 0,
      totalCollectedAmount: (json['totalCollectedAmount'] ?? 0).toDouble(),
      totalPendingAmount: (json['totalPendingAmount'] ?? 0).toDouble(),
      guestPending: json['guestPending'] ?? 0,
      stayDetails: json['stayDetails'] != null
          ? FrontOfficeDashboardStayDetails.fromJson(json['stayDetails'])
          : null,
    );
  }
}

class FrontOfficeDashboardStayDetails {
  final int total;
  final int occupied;
  final int dirty;
  final int maintenance;
  final int reserved;
  final int clean;
  final int vip;
  final int agent;

  FrontOfficeDashboardStayDetails({
    required this.total,
    required this.occupied,
    required this.dirty,
    required this.maintenance,
    required this.reserved,
    required this.clean,
    required this.vip,
    required this.agent,
  });

  factory FrontOfficeDashboardStayDetails.fromJson(Map<String, dynamic> json) {
    return FrontOfficeDashboardStayDetails(
      total: json['total'] ?? 0,
      occupied: json['occupied'] ?? 0,
      dirty: json['dirty'] ?? 0,
      maintenance: json['maintenance'] ?? 0,
      reserved: json['reserved'] ?? 0,
      clean: json['clean'] ?? 0,
      vip: json['vip'] ?? 0,
      agent: json['agent'] ?? 0,
    );
  }
}

class ReservationConsolidation {
  final List<FDDashboardDepartureBooking> todaysDepartures;
  final List<FDDashboardArrivalBooking> todaysArrival;
  final List<FDDashboardReservation> nextSixDaysArrivals;

  ReservationConsolidation({
    required this.todaysDepartures,
    required this.todaysArrival,
    required this.nextSixDaysArrivals,
  });

  factory ReservationConsolidation.fromJson(Map<String, dynamic> json) {
    return ReservationConsolidation(
      todaysDepartures: json['todaysDepartures'] != null
          ? (json['todaysDepartures'] as List).map((e) => FDDashboardDepartureBooking.fromJson(e)).toList() : [],
      todaysArrival: json['todaysArrival'] != null
          ? (json['todaysArrival'] as List).map((e) => FDDashboardArrivalBooking.fromJson(e)).toList() : [],
      nextSixDaysArrivals: json['nextSixDaysArrivals'] != null
          ? (json['nextSixDaysArrivals'] as List).map((e) => FDDashboardReservation.fromJson(e)).toList() : [],
    );
  }
}

class FDDashboardReservation {
  final int arrivalCount;
  final String date;

  FDDashboardReservation({
    required this.arrivalCount,
    required this.date,
  });

  factory FDDashboardReservation.fromJson(Map<String, dynamic> json) {
    return FDDashboardReservation(
      arrivalCount: json['arrivalCount'] ?? 0,
      date: json['date'] ?? "",
    );
  }
}

class FDDashboardArrivalBooking {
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
  final List<FDDashboardArrivalRoomDetail> roomDetails;
  final List<FDDashboardArrivalCustomerDetail> customerDetails;
  final List<FDDashboardArrivalPaymentDetail> paymentDetails;

  FDDashboardArrivalBooking({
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

  factory FDDashboardArrivalBooking.fromJson(Map<String, dynamic> json) {
    return FDDashboardArrivalBooking(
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
          .map((e) => FDDashboardArrivalRoomDetail.fromJson(e))
          .toList()
          : [],
      customerDetails: json['customerDetails'] != null
          ? (json['customerDetails'] as List)
          .map((e) => FDDashboardArrivalCustomerDetail.fromJson(e))
          .toList()
          : [],
      paymentDetails: json['paymentDetails'] != null
          ? (json['paymentDetails'] as List)
          .map((e) => FDDashboardArrivalPaymentDetail.fromJson(e))
          .toList()
          : [],
    );
  }
}

class FDDashboardArrivalRoomDetail {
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
  final List<FDDashboardArrivalTaxDetail> taxes;
  final List<dynamic> addOnDetails;
  final List<dynamic> packageDetails;
  final List<dynamic> serviceDetails;
  final List<FDDashboardArrivalRoomTypeImage> roomTypeImages;
  final List<dynamic> orderDetails;

  FDDashboardArrivalRoomDetail({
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

  factory FDDashboardArrivalRoomDetail.fromJson(Map<String, dynamic> json) {
    return FDDashboardArrivalRoomDetail(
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
          .map((e) => FDDashboardArrivalTaxDetail.fromJson(e))
          .toList(),
      addOnDetails: json['addOnDetails'] ?? [],
      packageDetails: json['packageDetails'] ?? [],
      serviceDetails: json['serviceDetails'] ?? [],
      roomTypeImages: (json['roomTypeImages'] as List)
          .map((e) => FDDashboardArrivalRoomTypeImage.fromJson(e)).toList(),
      orderDetails: json['orderDetails'] ?? [],
    );
  }
}

class FDDashboardArrivalTaxDetail {
  final int taxId;
  final String taxName;
  final double taxPercentage;
  final double taxAmount;

  FDDashboardArrivalTaxDetail({
    required this.taxId,
    required this.taxName,
    required this.taxPercentage,
    required this.taxAmount,
  });

  factory FDDashboardArrivalTaxDetail.fromJson(Map<String, dynamic> json) {
    return FDDashboardArrivalTaxDetail(
      taxId: json['taxId'] ?? 0,
      taxName: json['taxName'] ?? "",
      taxPercentage: (json['taxPercentage'] ?? 0).toDouble(),
      taxAmount: (json['taxAmount'] ?? 0).toDouble(),
    );
  }
}

class FDDashboardArrivalRoomTypeImage {
  final int imageId;
  final String imagePath;

  FDDashboardArrivalRoomTypeImage({
    required this.imageId,
    required this.imagePath,
  });

  factory FDDashboardArrivalRoomTypeImage.fromJson(Map<String, dynamic> json) {
    return FDDashboardArrivalRoomTypeImage(
      imageId: json['imageId'] ?? 0,
      imagePath: json['imagePath'] ?? "",
    );
  }
}

class FDDashboardArrivalCustomerDetail {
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

  FDDashboardArrivalCustomerDetail({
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

  factory FDDashboardArrivalCustomerDetail.fromJson(Map<String, dynamic> json) {
    return FDDashboardArrivalCustomerDetail(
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

class FDDashboardArrivalPaymentDetail {
  final int paymentId;
  final int referenceId;
  final String? referenceType;
  final double paidAmount;
  final String paymentType;
  final String paymentDate;

  FDDashboardArrivalPaymentDetail({
    required this.paymentId,
    required this.referenceId,
    required this.referenceType,
    required this.paidAmount,
    required this.paymentType,
    required this.paymentDate,
  });

  factory FDDashboardArrivalPaymentDetail.fromJson(Map<String, dynamic> json) {
    return FDDashboardArrivalPaymentDetail(
      paymentId: json['paymentId'] ?? 0,
      referenceId: json['referenceId'] ?? 0,
      referenceType: json['referenceType'],
      paidAmount: (json['paidamount'] ?? 0).toDouble(),
      paymentType: json['paymentType'] ?? "",
      paymentDate: json['paymentDate'] ?? "",
    );
  }
}


class FDDashboardDepartureBooking {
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
  final List<FDDashboardDepartureRoomDetail> roomDetails;
  final List<FDDashboardDepartureCustomerDetail> customerDetails;
  final List<FDDashboardDeparturePaymentDetail> paymentDetails;

  FDDashboardDepartureBooking({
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

  factory FDDashboardDepartureBooking.fromJson(Map<String, dynamic> json) {
    return FDDashboardDepartureBooking(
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
          .map((e) => FDDashboardDepartureRoomDetail.fromJson(e))
          .toList()
          : [],
      customerDetails: json['customerDetails'] != null
          ? (json['customerDetails'] as List)
          .map((e) => FDDashboardDepartureCustomerDetail.fromJson(e))
          .toList()
          : [],
      paymentDetails: json['paymentDetails'] != null
          ? (json['paymentDetails'] as List)
          .map((e) => FDDashboardDeparturePaymentDetail.fromJson(e))
          .toList()
          : [],
    );
  }
}

class FDDashboardDepartureRoomDetail {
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
  final List<FDDashboardDepartureTaxDetail> taxes;
  final List<dynamic> addOnDetails;
  final List<dynamic> packageDetails;
  final List<dynamic> serviceDetails;
  final List<FDDashboardDepartureRoomTypeImage> roomTypeImages;
  final List<dynamic> orderDetails;

  FDDashboardDepartureRoomDetail({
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

  factory FDDashboardDepartureRoomDetail.fromJson(Map<String, dynamic> json) {
    return FDDashboardDepartureRoomDetail(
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
          .map((e) => FDDashboardDepartureTaxDetail.fromJson(e))
          .toList(),
      addOnDetails: json['addOnDetails'] ?? [],
      packageDetails: json['packageDetails'] ?? [],
      serviceDetails: json['serviceDetails'] ?? [],
      roomTypeImages: (json['roomTypeImages'] as List)
          .map((e) => FDDashboardDepartureRoomTypeImage.fromJson(e)).toList(),
      orderDetails: json['orderDetails'] ?? [],
    );
  }
}

class FDDashboardDepartureTaxDetail {
  final int taxId;
  final String taxName;
  final double taxPercentage;
  final double taxAmount;

  FDDashboardDepartureTaxDetail({
    required this.taxId,
    required this.taxName,
    required this.taxPercentage,
    required this.taxAmount,
  });

  factory FDDashboardDepartureTaxDetail.fromJson(Map<String, dynamic> json) {
    return FDDashboardDepartureTaxDetail(
      taxId: json['taxId'] ?? 0,
      taxName: json['taxName'] ?? "",
      taxPercentage: (json['taxPercentage'] ?? 0).toDouble(),
      taxAmount: (json['taxAmount'] ?? 0).toDouble(),
    );
  }
}

class FDDashboardDepartureRoomTypeImage {
  final int imageId;
  final String imagePath;

  FDDashboardDepartureRoomTypeImage({
    required this.imageId,
    required this.imagePath,
  });

  factory FDDashboardDepartureRoomTypeImage.fromJson(Map<String, dynamic> json) {
    return FDDashboardDepartureRoomTypeImage(
      imageId: json['imageId'] ?? 0,
      imagePath: json['imagePath'] ?? "",
    );
  }
}

class FDDashboardDepartureCustomerDetail {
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

  FDDashboardDepartureCustomerDetail({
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

  factory FDDashboardDepartureCustomerDetail.fromJson(Map<String, dynamic> json) {
    return FDDashboardDepartureCustomerDetail(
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

class FDDashboardDeparturePaymentDetail {
  final int paymentId;
  final int referenceId;
  final String? referenceType;
  final double paidAmount;
  final String paymentType;
  final String paymentDate;

  FDDashboardDeparturePaymentDetail({
    required this.paymentId,
    required this.referenceId,
    required this.referenceType,
    required this.paidAmount,
    required this.paymentType,
    required this.paymentDate,
  });

  factory FDDashboardDeparturePaymentDetail.fromJson(Map<String, dynamic> json) {
    return FDDashboardDeparturePaymentDetail(
      paymentId: json['paymentId'] ?? 0,
      referenceId: json['referenceId'] ?? 0,
      referenceType: json['referenceType'],
      paidAmount: (json['paidamount'] ?? 0).toDouble(),
      paymentType: json['paymentType'] ?? "",
      paymentDate: json['paymentDate'] ?? "",
    );
  }
}

