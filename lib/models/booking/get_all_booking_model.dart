// payroll/booking/booking_response_model.dart
class BookingResponse {
  final String message;
  final List<Booking> bookings;

  BookingResponse({required this.message, required this.bookings});

  factory BookingResponse.fromJson(Map<String, dynamic> json) {
    return BookingResponse(
      message: json['message'] ?? '',
      bookings:
          (json['bookings'] as List<dynamic>?)
              ?.map((e) => Booking.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class Booking {
  final int bookingId;
  final String bookingCode;
  final int branchId;
  final String branchName;
  final DateTime? checkInDate;
  final DateTime? checkOutDate;
  final int adultCount;
  final int childCount;
  final int noOfDays;
  final int totalNoOfRoom;
  final String bookingStatus;
  final String? roomTypeName;
  final String source;
  final String? bookedBy;
  final String? paymentType;
  final String? paymentStatus;
  final String? billTo;
  final String specialRequest;
  final double subTotal;
  final double grandTotal;
  final double totalPaidAmount;
  final List<RoomDetail> roomDetails;
  final List<CustomerDetail> customerDetails;
  final List<PaymentDetail> paymentDetails;

  Booking({
    required this.bookingId,
    required this.bookingCode,
    required this.branchId,
    required this.branchName,
    this.checkInDate,
    this.checkOutDate,
    required this.adultCount,
    required this.childCount,
    required this.noOfDays,
    required this.bookingStatus,
    required this.totalNoOfRoom,
    this.roomTypeName,
    required this.source,
    this.bookedBy,
    this.paymentType,
    this.paymentStatus,
    this.billTo,
    required this.specialRequest,
    required this.subTotal,
    required this.grandTotal,
    required this.totalPaidAmount,
    required this.roomDetails,
    required this.customerDetails,
    required this.paymentDetails, // New field
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      bookingId: json['bookingId'] ?? 0,
      bookingCode: json['bookingCode'] ?? '',
      branchId: json['branchId'] ?? 0,
      branchName: json['branchName'] ?? '',
      checkInDate: json['checkInDate'] != null && json['checkInDate'] is String
          ? DateTime.tryParse(json['checkInDate'])
          : null,
      checkOutDate:
          json['checkOutDate'] != null && json['checkOutDate'] is String
          ? DateTime.tryParse(json['checkOutDate'])
          : null,
      adultCount: json['adultCount'] ?? 0,
      childCount: json['childCount'] ?? 0,
      noOfDays: json['noOfDays'] ?? 0,
      totalNoOfRoom: json['totalNoOfRoom'] ?? 0,
      bookingStatus: json['bookingStatus'] ?? '',
      roomTypeName: json['roomTypeName'],
      source: json['source'] ?? '',
      bookedBy: json['bookedBy'],
      paymentType: json['paymentType'],
      paymentStatus: json['paymentStatus'],
      billTo: json['billTo'],
      specialRequest: json['specialRequest'] ?? '',
      subTotal: _parseDouble(json['subTotal']),
      grandTotal: _parseDouble(json['grandTotal']),
      totalPaidAmount: _parseDouble(json['totalPaidAmount']),
      roomDetails:
          (json['roomDetails'] as List<dynamic>?)
              ?.map((e) => RoomDetail.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      customerDetails:
          (json['customerDetails'] as List<dynamic>?)
              ?.map((e) => CustomerDetail.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      paymentDetails: // New field
          (json['paymentDetails'] as List<dynamic>?)
              ?.map((e) => PaymentDetail.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  // Helper method to get primary guest
  CustomerDetail? get primaryGuest {
    try {
      // Find the primary guest. This will throw if not found.
      return customerDetails.firstWhere((guest) => guest.primaryGuest == true);
    } on StateError {
      // If no primary guest is found, return the first guest if the list is not empty.
      if (customerDetails.isNotEmpty) {
        return customerDetails.first;
      }
      // If there are no guests at all, return null.
      return null;
    }
  }

  bool hasRoomWithStatus(String status) {
    return roomDetails.any(
      (room) => room.bookingStatus.toLowerCase() == status.toLowerCase(),
    );
  }

  // Helper method to get the main booking status (considers all rooms)
  String get overallBookingStatus {
    return bookingStatus;
  }

  // Helper method to get earliest check-in date
  DateTime? get earliestCheckInDate {
    if (roomDetails.isEmpty) return checkInDate;
    final roomCheckInDates = roomDetails
        .map((room) => room.checkInDate)
        .where((date) => date != null)
        .cast<DateTime>()
        .toList();

    if (roomCheckInDates.isEmpty) return checkInDate;
    return roomCheckInDates.reduce((a, b) => a.isBefore(b) ? a : b);
  }

  // Helper method to get latest check-out date
  DateTime? get latestCheckOutDate {
    if (roomDetails.isEmpty) return checkOutDate;
    final roomCheckOutDates = roomDetails
        .map((room) => room.checkOutDate)
        .where((date) => date != null)
        .cast<DateTime>()
        .toList();

    if (roomCheckOutDates.isEmpty) return checkOutDate;
    return roomCheckOutDates.reduce((a, b) => a.isAfter(b) ? a : b);
  }

  // Helper to check if booking is checked in
  bool get isCheckedIn => overallBookingStatus == 'CheckedIn';

  // Helper to check if booking is reserved
  bool get isReserved => overallBookingStatus == 'Reserved';
}

class RoomDetail {
  final int bookRoomMapId;
  final int roomTypeId;
  final String roomTypeName;
  final int? roomId;
  final DateTime checkInDate;
  final DateTime checkOutDate;
  final int bookingStatusId;
  final String bookingStatus;
  final String? roomNo;
  final int noOfAdult;
  final int noOfChild;
  final double basePrice;
  final double discountPercentage;
  final double discountPrice;
  final double totalPrice;
  final List<Tax> taxes;
  final List<AddOnDetail> addOnDetails;
  final List<BookingPackageDetail> packageDetails;
  final List<ServiceDetail> serviceDetails;

  RoomDetail({
    required this.bookRoomMapId,
    required this.roomTypeId,
    required this.roomTypeName,
    this.roomId,
    required this.checkInDate,
    required this.checkOutDate,
    required this.bookingStatusId,
    required this.bookingStatus,
    this.roomNo,
    required this.noOfAdult,
    required this.noOfChild,
    required this.basePrice,
    required this.discountPercentage,
    required this.discountPrice,
    required this.totalPrice,
    required this.taxes,
    required this.addOnDetails,
    required this.packageDetails,
    required this.serviceDetails, // New field
  });

  factory RoomDetail.fromJson(Map<String, dynamic> json) {
    return RoomDetail(
      bookRoomMapId: json['bookRoomMapId'] ?? 0,
      roomTypeId: json['roomTypeId'] ?? 0,
      roomTypeName: json['roomTypeName'] ?? '',
      roomId: json['roomId'],
      checkInDate: DateTime.parse(
        json['checkInDate']?.toString() ?? DateTime.now().toString(),
      ),
      checkOutDate: DateTime.parse(
        json['checkOutDate']?.toString() ?? DateTime.now().toString(),
      ),
      bookingStatusId: json['bookingStatusId'] ?? 0,
      bookingStatus: json['bookingStatus'] ?? '',
      roomNo: json['roomNo'],
      noOfAdult: json['noOfAdult'] ?? 0,
      noOfChild: json['noOfChild'] ?? 0,
      basePrice: Booking._parseDouble(json['basePrice']),
      discountPercentage: Booking._parseDouble(json['discountPercentage']),
      discountPrice: Booking._parseDouble(json['discountPrice']),
      totalPrice: Booking._parseDouble(json['totalPrice']),
      taxes:
          (json['taxes'] as List<dynamic>?)
              ?.map((e) => Tax.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      addOnDetails:
          (json['addOnDetails'] as List<dynamic>?)
              ?.map((e) => AddOnDetail.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      packageDetails:
          (json['packageDetails'] as List<dynamic>?)
              ?.map(
                (e) => BookingPackageDetail.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          [],
      serviceDetails: // New field
          (json['serviceDetails'] as List<dynamic>?)
              ?.map((e) => ServiceDetail.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  // Helper method to calculate nights
  int get calculatedNights {
    return checkOutDate.difference(checkInDate).inDays;
  }

  // Helper to check if room is assigned
  bool get isRoomAssigned => roomId != null && roomNo != null;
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
      taxPercentage: Booking._parseDouble(json['taxPercentage']),
      taxAmount: Booking._parseDouble(json['taxAmount']),
    );
  }
}

class AddOnDetail {
  final int bookingAddOnMapId;
  final int addOnId;
  final String addOnName; // New field
  final double basedPrice;
  final double totalPrice;
  final List<Tax> taxes;

  AddOnDetail({
    required this.bookingAddOnMapId,
    required this.addOnId,
    required this.addOnName, // New field
    required this.basedPrice,
    required this.totalPrice,
    required this.taxes,
  });

  factory AddOnDetail.fromJson(Map<String, dynamic> json) {
    return AddOnDetail(
      bookingAddOnMapId: json['bookingAddOnMapId'] ?? 0,
      addOnId: json['addOnId'] ?? 0,
      addOnName: json['addOnName'] ?? '', // New field
      basedPrice: Booking._parseDouble(json['basedPrice']),
      totalPrice: Booking._parseDouble(json['totalPrice']),
      taxes:
          (json['taxes'] as List<dynamic>?)
              ?.map((e) => Tax.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class BookingPackageDetail {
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
  final List<BookingPackageImage> images;

  BookingPackageDetail({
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

  factory BookingPackageDetail.fromJson(Map<String, dynamic> json) {
    return BookingPackageDetail(
      bookingPackageMapId: json['bookingPackageMapId'] ?? 0,
      packageId: json['packageId'] ?? 0,
      packageName: json['packageName'] ?? '',
      noOfDays: json['noOfDays'] ?? 0,
      totalNoOfPerson: json['totalNoOfPerson'] ?? 0,
      basePrice: Booking._parseDouble(json['basePrice']),
      discountPercentage: Booking._parseDouble(json['discountPercentage']),
      discountPrice: Booking._parseDouble(json['discountPrice']),
      totalPrice: Booking._parseDouble(json['totalPrice']),
      taxes:
          (json['taxes'] as List<dynamic>?)
              ?.map((e) => Tax.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      images:
          (json['images'] as List<dynamic>?)
              ?.map(
                (e) => BookingPackageImage.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          [],
    );
  }
}

class BookingPackageImage {
  final int imageId;
  final String imagePath;

  BookingPackageImage({required this.imageId, required this.imagePath});

  factory BookingPackageImage.fromJson(Map<String, dynamic> json) {
    return BookingPackageImage(
      imageId: json['imageId'] ?? 0,
      imagePath: json['imagePath'] ?? '',
    );
  }
}

// New ServiceDetail class
class ServiceDetail {
  final int serviceId;
  final String serviceName;
  final int quantity;
  final double basePrice;
  final double totalPrice;
  final List<Tax> serviceTaxDetails;

  ServiceDetail({
    required this.serviceId,
    required this.serviceName,
    required this.quantity,
    required this.basePrice,
    required this.totalPrice,
    required this.serviceTaxDetails,
  });

  factory ServiceDetail.fromJson(Map<String, dynamic> json) {
    return ServiceDetail(
      serviceId: json['serviceId'] ?? 0,
      serviceName: json['serviceName'] ?? '',
      quantity: json['quantity'] ?? 0,
      basePrice: Booking._parseDouble(json['basePrice']),
      totalPrice: Booking._parseDouble(json['totalPrice']),
      serviceTaxDetails:
          (json['serviceTaxDetails'] as List<dynamic>?)
              ?.map((e) => Tax.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

// New PaymentDetail class
class PaymentDetail {
  final int paymentId;
  final int referenceId;
  final String? referenceType;
  final double paidAmount;
  final String paymentType;
  final DateTime paymentDate;

  PaymentDetail({
    required this.paymentId,
    required this.referenceId,
    this.referenceType,
    required this.paidAmount,
    required this.paymentType,
    required this.paymentDate,
  });

  factory PaymentDetail.fromJson(Map<String, dynamic> json) {
    return PaymentDetail(
      paymentId: json['paymentId'] ?? 0,
      referenceId: json['referenceId'] ?? 0,
      referenceType: json['referenceType'],
      paidAmount: Booking._parseDouble(json['paidamount']),
      paymentType: json['paymentType'] ?? '',
      paymentDate: DateTime.parse(
        json['paymentDate']?.toString() ?? DateTime.now().toString(),
      ),
    );
  }
}

class CustomerDetail {
  final int guestDetailId;
  final int customerId;
  final String customerName;
  final String name;
  final String email;
  final String? gender;
  final int? mobile;
  final DateTime? dateOfBirth;
  final String country;
  final String state;
  final String city;
  final String address;
  final String? specialRequest;
  final bool primaryGuest;
  final List<BookingGuestDocument> documents;

  CustomerDetail({
    required this.guestDetailId,
    required this.customerId,
    required this.customerName,
    required this.name,
    required this.email,
    this.gender,
    this.mobile,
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
      gender: json['gender'],
      mobile: json['mobile'] is int
          ? json['mobile']
          : int.tryParse(json['mobile']?.toString() ?? ''),
      dateOfBirth: json['dateOfBirth'] != null && json['dateOfBirth'] is String
          ? DateTime.tryParse(json['dateOfBirth'])
          : null,
      country: json['country'] ?? '',
      state: json['state'] ?? '',
      city: json['city'] ?? '',
      address: json['address'] ?? '',
      specialRequest: json['specialRequest'],
      primaryGuest: json['primaryGuest'] ?? false,
      documents:
          (json['documents'] as List<dynamic>?)
              ?.map(
                (e) => BookingGuestDocument.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          [],
    );
  }

  // Helper to format mobile number as string
  String get mobileFormatted {
    if (mobile == null) return '';
    return mobile.toString();
  }
}

class BookingGuestDocument {
  final int? documentId;
  final int? size;
  final String documentType;
  final String idNumber;
  final String documentUrl;

  BookingGuestDocument({
    this.documentId,
    this.size,
    required this.documentType,
    required this.idNumber,
    required this.documentUrl,
  });

  factory BookingGuestDocument.fromJson(Map<String, dynamic> json) {
    return BookingGuestDocument(
      documentId: json['documentId'],
      size: json['size'],
      documentType: json['documentType'] ?? '',
      idNumber: json['idNumber'] ?? '',
      documentUrl:
          json['documentUrl'] ?? json['document'] ?? '', // Check both fields
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (documentId != null) 'documentId': documentId,
      if (size != null) 'size': size,
      'documentType': documentType,
      'idNumber': idNumber,
      'documentUrl': documentUrl,
    };
  }
}
