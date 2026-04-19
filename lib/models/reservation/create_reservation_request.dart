// payroll/booking/reservation_request_model.dart

class ReservationRequestModel {
  final int propertyId;
  final int totalGuestsAdult;
  final int totalGuestsChild;
  final int totalRoomCount;
  final int durationNights;
  final String reservationSource;
  final bool isCheckedIn;
  final DateTime checkInDateTime;
  final DateTime checkOutDateTime;
  final List<RoomBookingInfo> roomBookings;
  final List<GuestInformation> guestInformations;
  final double amountBeforeTax;
  final double amountAfterTax;
  final double discountRate;
  final String specialInstructions;
  final double amountPaid;
  final String reservedByPerson;
  final String paymentMethod;
  final String paymentState;
  final String invoiceRecipient;
  final String? razorpayOrderReference;
  final String? razorpayPaymentReference;
  final String? razorpayAuthSignature;

  ReservationRequestModel({
    required this.propertyId,
    required this.totalGuestsAdult,
    required this.totalGuestsChild,
    required this.totalRoomCount,
    required this.durationNights,
    required this.reservationSource,
    required this.isCheckedIn,
    required this.checkInDateTime,
    required this.checkOutDateTime,
    required this.roomBookings,
    required this.guestInformations,
    required this.amountBeforeTax,
    required this.amountAfterTax,
    required this.discountRate,
    required this.specialInstructions,
    required this.amountPaid,
    required this.reservedByPerson,
    required this.paymentMethod,
    required this.paymentState,
    required this.invoiceRecipient,
    this.razorpayOrderReference,
    this.razorpayPaymentReference,
    this.razorpayAuthSignature,
  });

  factory ReservationRequestModel.fromJson(Map<String, dynamic> json) {
    return ReservationRequestModel(
      propertyId: json['branchId'] ?? 0,
      totalGuestsAdult: json['totalAdultCount'] ?? 0,
      totalGuestsChild: json['totalChildCount'] ?? 0,
      totalRoomCount: json['totalNoOfRooms'] ?? 0,
      durationNights: json['noOfDays'] ?? 0,
      reservationSource: json['source'] ?? '',
      isCheckedIn: json['isCheckedIn'] ?? false,
      checkInDateTime: DateTime.parse(
        json['checkInDate'] ?? DateTime.now().toIso8601String(),
      ),
      checkOutDateTime: DateTime.parse(
        json['checkOutDate'] ?? DateTime.now().toIso8601String(),
      ),

      roomBookings: (json['roomDetails'] as List? ?? [])
          .map((item) => RoomBookingInfo.fromJson(item))
          .toList(),
      guestInformations: (json['customerDetails'] as List? ?? [])
          .map((item) => GuestInformation.fromJson(item))
          .toList(),
      amountBeforeTax: (json['subTotal'] ?? 0).toDouble(),
      amountAfterTax: (json['grandTotal'] ?? 0).toDouble(),
      discountRate: (json['discountPercentage'] ?? 0).toDouble(),
      specialInstructions: json['specialRequest'] ?? '',
      amountPaid: (json['totalPaid'] ?? 0).toDouble(),
      reservedByPerson: json['bookedBy'] ?? '',
      paymentMethod: json['paymentType'] ?? '',
      paymentState: json['paymentStatus'] ?? '',
      invoiceRecipient: json['billTo'] ?? '',
      razorpayOrderReference: json['razorpayOrderId'],
      razorpayPaymentReference: json['razorpayPaymentId'],
      razorpayAuthSignature: json['razorpaySignature'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'branchId': propertyId,
      'totalAdultCount': totalGuestsAdult,
      'totalChildCount': totalGuestsChild,
      'totalNoOfRooms': totalRoomCount,
      'noOfDays': durationNights,
      'source': reservationSource,
      'isCheckedIn': isCheckedIn,
      'checkInDate': checkInDateTime.toIso8601String(),
      'checkOutDate': checkOutDateTime.toIso8601String(),
      'roomDetails': roomBookings.map((room) => room.toJson()).toList(),
      'customerDetails': guestInformations
          .map((guest) => guest.toJson())
          .toList(),
      'subTotal': amountBeforeTax,
      'grandTotal': amountAfterTax,
      'discountPercentage': discountRate,
      'specialRequest': specialInstructions,
      'totalPaid': amountPaid,
      'bookedBy': reservedByPerson,
      'paymentType': paymentMethod,
      'paymentStatus': paymentState,
      'billTo': invoiceRecipient,
      'razorpayOrderId': razorpayOrderReference,
      'razorpayPaymentId': razorpayPaymentReference,
      'razorpaySignature': razorpayAuthSignature,
    };
  }
}

class RoomBookingInfo {
  final int roomCategoryId;
  final int guestCountAdult;
  final int guestCountChild;
  final DateTime checkInDateTime;
  final DateTime checkOutDateTime;
  final double baseRate;
  final int roomIdentifier;
  final String roomNumber;
  final double discountPercent;
  final double discountValue;
  final double totalRoomCharge;
  final List<RoomTaxInfo> roomTaxes;
  final AddonBookingInfo? addonDetails;
  final PackageBookingInfo? packageDetail;
  final List<ServiceBookingInfo>?
  serviceDetails; // ✅ Added nullable serviceDetails
  final bool isCheckedIn;

  RoomBookingInfo({
    required this.roomCategoryId,
    required this.guestCountAdult,
    required this.guestCountChild,
    required this.checkInDateTime,
    required this.checkOutDateTime,
    required this.baseRate,
    required this.roomIdentifier,
    required this.roomNumber,
    required this.discountPercent,
    required this.discountValue,
    required this.totalRoomCharge,
    required this.roomTaxes,
    this.addonDetails,
    this.packageDetail,
    this.serviceDetails, // ✅ Added to constructor
    required this.isCheckedIn,
  });

  factory RoomBookingInfo.fromJson(Map<String, dynamic> json) {
    return RoomBookingInfo(
      roomCategoryId: json['roomTypeId'] ?? 0,
      guestCountAdult: json['adultCount'] ?? 0,
      guestCountChild: json['childCount'] ?? 0,
      checkInDateTime: DateTime.parse(
        json['checkInDate'] ?? DateTime.now().toIso8601String(),
      ),
      checkOutDateTime: DateTime.parse(
        json['checkOutDate'] ?? DateTime.now().toIso8601String(),
      ),
      baseRate: (json['basePrice'] ?? 0).toDouble(),
      roomIdentifier: json['roomId'] ?? 0,
      roomNumber: json['roomsNo'] ?? '',
      discountPercent: (json['discountPercentage'] ?? 0).toDouble(),
      discountValue: (json['discountAmount'] ?? 0).toDouble(),
      totalRoomCharge: (json['totalPrice'] ?? 0).toDouble(),
      roomTaxes: (json['roomTaxDetails'] as List? ?? [])
          .map((item) => RoomTaxInfo.fromJson(item))
          .toList(),
      addonDetails: json['addOnDetails'] != null
          ? AddonBookingInfo.fromJson(json['addOnDetails'])
          : null,
      packageDetail: json['packageDetail'] != null
          ? PackageBookingInfo.fromJson(json['packageDetail'])
          : null,
      serviceDetails:
          (json['serviceDetails'] as List?) // ✅ Added mapping
              ?.map((item) => ServiceBookingInfo.fromJson(item))
              .toList(),
      isCheckedIn: json['checkedIn'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'roomTypeId': roomCategoryId,
      'adultCount': guestCountAdult,
      'childCount': guestCountChild,
      'checkInDate': checkInDateTime.toIso8601String(),
      'checkOutDate': checkOutDateTime.toIso8601String(),
      'basePrice': baseRate,
      'roomId': roomIdentifier,
      'roomsNo': roomNumber,
      'discountPercentage': discountPercent,
      'discountAmount': discountValue,
      'totalPrice': totalRoomCharge,
      'roomTaxDetails': roomTaxes.map((tax) => tax.toJson()).toList(),
      'addOnDetails': addonDetails?.toJson(),
      'packageDetail': packageDetail?.toJson(),
      'serviceDetails': serviceDetails
          ?.map((s) => s.toJson())
          .toList(), // ✅ Added toJson mapping
      'checkedIn': isCheckedIn,
    };
  }
}

class RoomTaxInfo {
  final int taxId;
  final String taxName;
  final double taxRate;
  final double taxAmount;

  RoomTaxInfo({
    required this.taxId,
    required this.taxName,
    required this.taxRate,
    required this.taxAmount,
  });

  factory RoomTaxInfo.fromJson(Map<String, dynamic> json) {
    return RoomTaxInfo(
      taxId: json['taxId'] ?? 0,
      taxName: json['taxName'] ?? '',
      taxRate: (json['taxPercentage'] ?? 0).toDouble(),
      taxAmount: (json['taxAmount'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'taxId': taxId,
      'taxName': taxName,
      'taxPercentage': taxRate,
      'taxAmount': taxAmount,
    };
  }
}

class AddonBookingInfo {
  final int addonIdentifier;
  final double baseRate;
  final double totalCharge;
  final List<AddonTaxInfo> addonTaxes;

  AddonBookingInfo({
    required this.addonIdentifier,
    required this.baseRate,
    required this.totalCharge,
    required this.addonTaxes,
  });

  factory AddonBookingInfo.fromJson(Map<String, dynamic> json) {
    return AddonBookingInfo(
      addonIdentifier: json['addOnId'] ?? 0,
      baseRate: (json['basePrice'] ?? 0).toDouble(),
      totalCharge: (json['totalPrice'] ?? 0).toDouble(),
      addonTaxes: (json['addOnTaxDetails'] as List? ?? [])
          .map((item) => AddonTaxInfo.fromJson(item))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'addOnId': addonIdentifier,
      'basePrice': baseRate,
      'totalPrice': totalCharge,
      'addOnTaxDetails': addonTaxes.map((tax) => tax.toJson()).toList(),
    };
  }
}

class AddonTaxInfo {
  final int taxId;
  final String taxName;
  final double taxRate;
  final double taxAmount;

  AddonTaxInfo({
    required this.taxId,
    required this.taxName,
    required this.taxRate,
    required this.taxAmount,
  });

  factory AddonTaxInfo.fromJson(Map<String, dynamic> json) {
    return AddonTaxInfo(
      taxId: json['taxId'] ?? 0,
      taxName: json['taxName'] ?? '',
      taxRate: (json['taxPercentage'] ?? 0).toDouble(),
      taxAmount: (json['taxAmount'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'taxId': taxId,
      'taxName': taxName,
      'taxPercentage': taxRate,
      'taxAmount': taxAmount,
    };
  }
}

class PackageBookingInfo {
  final int packageIdentifier;
  final int totalPersonCount;
  final double discountPercent;
  final double discountValue;
  final double baseRate;
  final double totalPackageCharge;
  final List<PackageTaxInfo> packageTaxes;

  PackageBookingInfo({
    required this.packageIdentifier,
    required this.totalPersonCount,
    required this.discountPercent,
    required this.discountValue,
    required this.baseRate,
    required this.totalPackageCharge,
    required this.packageTaxes,
  });

  factory PackageBookingInfo.fromJson(Map<String, dynamic> json) {
    return PackageBookingInfo(
      packageIdentifier: json['packageId'] ?? 0,
      totalPersonCount: json['totalNoOfPerson'] ?? 0,
      discountPercent: (json['discountPercentage'] ?? 0).toDouble(),
      discountValue: (json['discountPrice'] ?? 0).toDouble(),
      baseRate: (json['basePrice'] ?? 0).toDouble(),
      totalPackageCharge: (json['totalPrice'] ?? 0).toDouble(),
      packageTaxes: (json['packageTaxDetails'] as List? ?? [])
          .map((item) => PackageTaxInfo.fromJson(item))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'packageId': packageIdentifier,
      'totalNoOfPerson': totalPersonCount,
      'discountPercentage': discountPercent,
      'discountPrice': discountValue,
      'basePrice': baseRate,
      'totalPrice': totalPackageCharge,
      'packageTaxDetails': packageTaxes.map((tax) => tax.toJson()).toList(),
    };
  }
}

class PackageTaxInfo {
  final int taxId;
  final String taxName;
  final double taxRate;
  final double taxAmount;

  PackageTaxInfo({
    required this.taxId,
    required this.taxName,
    required this.taxRate,
    required this.taxAmount,
  });

  factory PackageTaxInfo.fromJson(Map<String, dynamic> json) {
    return PackageTaxInfo(
      taxId: json['taxId'] ?? 0,
      taxName: json['taxName'] ?? '',
      taxRate: (json['taxPercentage'] ?? 0).toDouble(),
      taxAmount: (json['taxAmount'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'taxId': taxId,
      'taxName': taxName,
      'taxPercentage': taxRate,
      'taxAmount': taxAmount,
    };
  }
}

class GuestInformation {
  final int? guestIdentifier;
  final String fullName;
  final String gender;
  final String emailAddress;
  final String mobileNumber;
  final String specialRequests;
  final String country;
  final String state;
  final String city;
  final String completeAddress;
  final DateTime? dateOfBirth;
  final bool isPrimaryGuest;
  final List<GuestDocument> guestDocuments;

  GuestInformation({
    this.guestIdentifier,
    required this.fullName,
    required this.gender,
    required this.emailAddress,
    required this.mobileNumber,
    required this.specialRequests,
    required this.country,
    required this.state,
    required this.city,
    required this.completeAddress,
    this.dateOfBirth,
    required this.isPrimaryGuest,
    required this.guestDocuments,
  });

  factory GuestInformation.fromJson(Map<String, dynamic> json) {
    return GuestInformation(
      guestIdentifier: json['customerId'],
      fullName: json['name'] ?? '',
      gender: json['gender'] ?? '',
      emailAddress: json['email'] ?? '',
      mobileNumber: json['mobileNo']?.toString() ?? '',
      specialRequests: json['specialRequest'] ?? '',
      country: json['country'] ?? '',
      state: json['state'] ?? '',
      city: json['city'] ?? '',
      completeAddress: json['address'] ?? '',
      dateOfBirth: json['dateOfBirth'] != null
          ? DateTime.parse(json['dateOfBirth'])
          : null,
      isPrimaryGuest: json['primaryGuest'] ?? false,
      guestDocuments: (json['guestDocuments'] as List? ?? [])
          .map((item) => GuestDocument.fromJson(item))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'customerId': guestIdentifier,
      'name': fullName,
      'gender': gender,
      'email': emailAddress,
      'mobileNo': int.tryParse(mobileNumber) ?? 0,
      'specialRequest': specialRequests,
      'country': country,
      'state': state,
      'city': city,
      'address': completeAddress,
      'dateOfBirth': dateOfBirth?.toIso8601String().split('T').first,
      'primaryGuest': isPrimaryGuest,
      'guestDocuments': guestDocuments.map((doc) => doc.toJson()).toList(),
    };
  }
}

class ServiceBookingInfo {
  final int? bookingServiceMapId;
  final int serviceId;
  final int quantity;
  final double basePrice;
  final double totalPrice;
  final List<ServiceTaxInfo> serviceTaxDetails;

  ServiceBookingInfo({
    this.bookingServiceMapId,
    required this.serviceId,
    required this.quantity,
    required this.basePrice,
    required this.totalPrice,
    required this.serviceTaxDetails,
  });

  factory ServiceBookingInfo.fromJson(Map<String, dynamic> json) {
    return ServiceBookingInfo(
      bookingServiceMapId: json['bookingServiceMapId'],
      serviceId: json['serviceId'] ?? 0,
      quantity: json['quantity'] ?? 0,
      basePrice: (json['basePrice'] ?? 0).toDouble(),
      totalPrice: (json['totalPrice'] ?? 0).toDouble(),
      serviceTaxDetails: (json['serviceTaxDetails'] as List? ?? [])
          .map((item) => ServiceTaxInfo.fromJson(item))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (bookingServiceMapId != null)
        'bookingServiceMapId': bookingServiceMapId,
      'serviceId': serviceId,
      'quantity': quantity,
      'basePrice': basePrice,
      'totalPrice': totalPrice,
      'serviceTaxDetails': serviceTaxDetails
          .map((tax) => tax.toJson())
          .toList(),
    };
  }
}

class ServiceTaxInfo {
  final int taxId;
  final String taxName;
  final double taxPercentage;
  final double taxAmount;

  ServiceTaxInfo({
    required this.taxId,
    required this.taxName,
    required this.taxPercentage,
    required this.taxAmount,
  });

  factory ServiceTaxInfo.fromJson(Map<String, dynamic> json) {
    return ServiceTaxInfo(
      taxId: json['taxId'] ?? 0,
      taxName: json['taxName'] ?? '',
      taxPercentage: (json['taxPercentage'] ?? 0).toDouble(),
      taxAmount: (json['taxAmount'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'taxId': taxId,
      'taxName': taxName,
      'taxPercentage': taxPercentage,
      'taxAmount': taxAmount,
    };
  }
}

class GuestDocument {
  final int? guestDocumentId;
  final int? size;
  final String documentType;
  final String documentNumber;
  final String document;

  GuestDocument({
    this.guestDocumentId,
    this.size,
    required this.documentType,
    required this.documentNumber,
    required this.document,
  });

  factory GuestDocument.fromJson(Map<String, dynamic> json) {
    return GuestDocument(
      guestDocumentId: json['guestDocumentId'],
      size: json['size'],
      documentType: json['documentType'] ?? '',
      documentNumber: json['idNumber'] ?? '',
      document: json['document'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (guestDocumentId != null) 'guestDocumentId': guestDocumentId,
      if (size != null) 'size': size,
      'documentType': documentType,
      'idNumber': documentNumber,
      'document': document,
    };
  }
}
