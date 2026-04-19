class UpdateBookingModel {
  final int branchId;
  final int totalAdultCount;
  final int totalChildCount;
  final int totalNoOfRooms;
  final int noOfDays;
  final String source;
  final List<UpdateRoomDetail> roomDetails;
  final List<UpdateCustomerDetail> customerDetails;
  final double subTotal;
  final double grandTotal;
  final double discountPercentage;
  final String specialRequest;
  final double totalPaid;
  final String? bookedBy;
  final String? paymentType;
  final List<PaymentDetail>? paymentDetails;
  final String? paymentStatus;
  final String? billTo;
  final String? razorpayOrderId;
  final String? razorpayPaymentId;
  final String? razorpaySignature;
  final int bookingId;
  final bool status;
  final bool isCheckedIn;
  final DateTime checkInDate;
  final DateTime checkOutDate;

  UpdateBookingModel({
    required this.branchId,
    required this.totalAdultCount,
    required this.totalChildCount,
    required this.totalNoOfRooms,
    required this.noOfDays,
    required this.source,
    required this.roomDetails,
    required this.customerDetails,
    required this.subTotal,
    required this.grandTotal,
    required this.discountPercentage,
    required this.specialRequest,
    required this.totalPaid,
    this.bookedBy,
    this.paymentType,
    this.paymentStatus,
    this.paymentDetails, // ✅ Nullable list
    this.billTo,
    this.razorpayOrderId,
    this.razorpayPaymentId,
    this.razorpaySignature,
    required this.bookingId,
    required this.status,
    required this.isCheckedIn,
    required this.checkInDate,
    required this.checkOutDate,
  });

  Map<String, dynamic> toJson() {
    return {
      'branchId': branchId,
      'totalAdultCount': totalAdultCount,
      'totalChildCount': totalChildCount,
      'totalNoOfRooms': totalNoOfRooms,
      'noOfDays': noOfDays,
      'source': source,
      'roomDetails': roomDetails.map((room) => room.toJson()).toList(),
      'customerDetails': customerDetails
          .map((customer) => customer.toJson())
          .toList(),
      'subTotal': subTotal,
      'grandTotal': grandTotal,
      'discountPercentage': discountPercentage,
      'specialRequest': specialRequest,
      'totalPaid': totalPaid,
      'bookedBy': bookedBy,
      'paymentType': paymentType,
      if (paymentDetails != null)
        'paymentDetails': paymentDetails!.map((p) => p.toJson()).toList(),
      'paymentStatus': paymentStatus,
      'billTo': billTo,
      'razorpayOrderId': razorpayOrderId,
      'razorpayPaymentId': razorpayPaymentId,
      'razorpaySignature': razorpaySignature,
      'bookingId': bookingId,
      'status': status,
      'isCheckedIn': isCheckedIn,
      'checkInDate': checkInDate.toIso8601String(),
      'checkOutDate': checkOutDate.toIso8601String(),
    };
  }

  factory UpdateBookingModel.fromJson(Map<String, dynamic> json) {
    return UpdateBookingModel(
      branchId: json['branchId'] ?? 0,
      totalAdultCount: json['totalAdultCount'] ?? 0,
      totalChildCount: json['totalChildCount'] ?? 0,
      totalNoOfRooms: json['totalNoOfRooms'] ?? 0,
      noOfDays: json['noOfDays'] ?? 0,
      source: json['source'] ?? '',
      roomDetails:
          (json['roomDetails'] as List<dynamic>?)
              ?.map((room) => UpdateRoomDetail.fromJson(room))
              .toList() ??
          [],
      customerDetails:
          (json['customerDetails'] as List<dynamic>?)
              ?.map((customer) => UpdateCustomerDetail.fromJson(customer))
              .toList() ??
          [],
      subTotal: (json['subTotal'] as num?)?.toDouble() ?? 0.0,
      grandTotal: (json['grandTotal'] as num?)?.toDouble() ?? 0.0,
      discountPercentage:
          (json['discountPercentage'] as num?)?.toDouble() ?? 0.0,
      specialRequest: json['specialRequest'] ?? '',
      totalPaid: (json['totalPaid'] as num?)?.toDouble() ?? 0.0,
      bookedBy: json['bookedBy'],
      paymentType: json['paymentType'],
      paymentStatus: json['paymentStatus'],
      paymentDetails: (json['paymentDetails'] as List<dynamic>?)
          ?.map((item) => PaymentDetail.fromJson(item))
          .toList(),
      billTo: json['billTo'],
      razorpayOrderId: json['razorpayOrderId'],
      razorpayPaymentId: json['razorpayPaymentId'],
      razorpaySignature: json['razorpaySignature'],
      bookingId: json['bookingId'] ?? 0,
      status: json['status'] ?? false,
      isCheckedIn: json['isCheckedIn'] ?? false,
      checkInDate: DateTime.parse(
        json['checkInDate'] ?? DateTime.now().toIso8601String(),
      ),
      checkOutDate: DateTime.parse(
        json['checkOutDate'] ?? DateTime.now().toIso8601String(),
      ),
    );
  }
}

class UpdateRoomDetail {
  final int roomTypeId;
  final int adultCount;
  final int childCount;
  final DateTime checkInDate;
  final DateTime checkOutDate;
  final double basePrice;
  final int? roomId;
  final String? roomsNo;
  final double discountPercentage;
  final double discountAmount;
  final double totalPrice;
  final List<UpdateRoomTaxDetail> roomTaxDetails;
  final UpdateAddOnDetails? addOnDetails;
  final UpdatePackageDetail? packageDetail;
  final List<ServiceBookingInfo>? serviceDetails;
  final bool checkedIn;

  UpdateRoomDetail({
    required this.roomTypeId,
    required this.adultCount,
    required this.childCount,
    required this.checkInDate,
    required this.checkOutDate,
    required this.basePrice,
    this.roomId,
    this.roomsNo,
    required this.discountPercentage,
    required this.discountAmount,
    required this.totalPrice,
    required this.roomTaxDetails,
    this.addOnDetails,
    this.packageDetail,
    this.serviceDetails, // ✅ Added to constructor
    required this.checkedIn,
  });

  Map<String, dynamic> toJson() {
    return {
      'roomTypeId': roomTypeId,
      'adultCount': adultCount,
      'childCount': childCount,
      'checkInDate': checkInDate.toIso8601String(),
      'checkOutDate': checkOutDate.toIso8601String(),
      'basePrice': basePrice,
      'roomId': roomId,
      'roomsNo': roomsNo,
      'discountPercentage': discountPercentage,
      'discountAmount': discountAmount,
      'totalPrice': totalPrice,
      'roomTaxDetails': roomTaxDetails.map((tax) => tax.toJson()).toList(),
      'addOnDetails': addOnDetails?.toJson(),
      'packageDetail': packageDetail?.toJson(),
      'serviceDetails': serviceDetails
          ?.map((s) => s.toJson())
          .toList(), // ✅ Added toJson mapping
      'isCheckedIn': checkedIn,
    };
  }

  factory UpdateRoomDetail.fromJson(Map<String, dynamic> json) {
    return UpdateRoomDetail(
      roomTypeId: json['roomTypeId'] ?? 0,
      adultCount: json['adultCount'] ?? 0,
      childCount: json['childCount'] ?? 0,
      checkInDate: DateTime.parse(
        json['checkInDate'] ?? DateTime.now().toIso8601String(),
      ),
      checkOutDate: DateTime.parse(
        json['checkOutDate'] ?? DateTime.now().toIso8601String(),
      ),
      basePrice: (json['basePrice'] as num?)?.toDouble() ?? 0.0,
      roomId: json['roomId'],
      roomsNo: json['roomsNo'],
      discountPercentage:
          (json['discountPercentage'] as num?)?.toDouble() ?? 0.0,
      discountAmount: (json['discountAmount'] as num?)?.toDouble() ?? 0.0,
      totalPrice: (json['totalPrice'] as num?)?.toDouble() ?? 0.0,
      roomTaxDetails:
          (json['roomTaxDetails'] as List<dynamic>?)
              ?.map((tax) => UpdateRoomTaxDetail.fromJson(tax))
              .toList() ??
          [],
      addOnDetails: json['addOnDetails'] != null
          ? UpdateAddOnDetails.fromJson(json['addOnDetails'])
          : null,
      packageDetail: json['packageDetail'] != null
          ? UpdatePackageDetail.fromJson(json['packageDetail'])
          : null,
      serviceDetails:
          (json['serviceDetails'] as List?) // ✅ Added mapping
              ?.map((item) => ServiceBookingInfo.fromJson(item))
              .toList(),
      checkedIn: json['isCheckedIn'] ?? false,
    );
  }
}

class UpdateRoomTaxDetail {
  final int taxId;
  final String taxName;
  final double taxPercentage;
  final double taxAmount;

  UpdateRoomTaxDetail({
    required this.taxId,
    required this.taxName,
    required this.taxPercentage,
    required this.taxAmount,
  });

  Map<String, dynamic> toJson() {
    return {
      'taxId': taxId,
      'taxName': taxName,
      'taxPercentage': taxPercentage,
      'taxAmount': taxAmount,
    };
  }

  factory UpdateRoomTaxDetail.fromJson(Map<String, dynamic> json) {
    return UpdateRoomTaxDetail(
      taxId: json['taxId'] ?? 0,
      taxName: json['taxName'] ?? '',
      taxPercentage: (json['taxPercentage'] as num?)?.toDouble() ?? 0.0,
      taxAmount: (json['taxAmount'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class UpdateAddOnDetails {
  final int addOnId;
  final double basePrice;
  final double totalPrice;
  final List<UpdateAddOnTaxDetail> addOnTaxDetails;

  UpdateAddOnDetails({
    required this.addOnId,
    required this.basePrice,
    required this.totalPrice,
    required this.addOnTaxDetails,
  });

  Map<String, dynamic> toJson() {
    return {
      'addOnId': addOnId,
      'basePrice': basePrice,
      'totalPrice': totalPrice,
      'addOnTaxDetails': addOnTaxDetails.map((tax) => tax.toJson()).toList(),
    };
  }

  factory UpdateAddOnDetails.fromJson(Map<String, dynamic> json) {
    return UpdateAddOnDetails(
      addOnId: json['addOnId'] ?? 0,
      basePrice: (json['basePrice'] as num?)?.toDouble() ?? 0.0,
      totalPrice: (json['totalPrice'] as num?)?.toDouble() ?? 0.0,
      addOnTaxDetails:
          (json['addOnTaxDetails'] as List<dynamic>?)
              ?.map((tax) => UpdateAddOnTaxDetail.fromJson(tax))
              .toList() ??
          [],
    );
  }
}

class UpdateAddOnTaxDetail {
  final int taxId;
  final String taxName;
  final double taxPercentage;
  final double taxAmount;

  UpdateAddOnTaxDetail({
    required this.taxId,
    required this.taxName,
    required this.taxPercentage,
    required this.taxAmount,
  });

  Map<String, dynamic> toJson() {
    return {
      'taxId': taxId,
      'taxName': taxName,
      'taxPercentage': taxPercentage,
      'taxAmount': taxAmount,
    };
  }

  factory UpdateAddOnTaxDetail.fromJson(Map<String, dynamic> json) {
    return UpdateAddOnTaxDetail(
      taxId: json['taxId'] ?? 0,
      taxName: json['taxName'] ?? '',
      taxPercentage: (json['taxPercentage'] as num?)?.toDouble() ?? 0.0,
      taxAmount: (json['taxAmount'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class UpdatePackageDetail {
  final int packageId;
  final int totalNoOfPerson;
  final double discountPercentage;
  final double discountPrice;
  final double basePrice;
  final double totalPrice;
  final List<UpdatePackageTaxDetail> packageTaxDetails;

  UpdatePackageDetail({
    required this.packageId,
    required this.totalNoOfPerson,
    required this.discountPercentage,
    required this.discountPrice,
    required this.basePrice,
    required this.totalPrice,
    required this.packageTaxDetails,
  });

  Map<String, dynamic> toJson() {
    return {
      'packageId': packageId,
      'totalNoOfPerson': totalNoOfPerson,
      'discountPercentage': discountPercentage,
      'discountPrice': discountPrice,
      'basePrice': basePrice,
      'totalPrice': totalPrice,
      'packageTaxDetails': packageTaxDetails
          .map((tax) => tax.toJson())
          .toList(),
    };
  }

  factory UpdatePackageDetail.fromJson(Map<String, dynamic> json) {
    return UpdatePackageDetail(
      packageId: json['packageId'] ?? 0,
      totalNoOfPerson: json['totalNoOfPerson'] ?? 0,
      discountPercentage:
          (json['discountPercentage'] as num?)?.toDouble() ?? 0.0,
      discountPrice: (json['discountPrice'] as num?)?.toDouble() ?? 0.0,
      basePrice: (json['basePrice'] as num?)?.toDouble() ?? 0.0,
      totalPrice: (json['totalPrice'] as num?)?.toDouble() ?? 0.0,
      packageTaxDetails:
          (json['packageTaxDetails'] as List<dynamic>?)
              ?.map((tax) => UpdatePackageTaxDetail.fromJson(tax))
              .toList() ??
          [],
    );
  }
}

class UpdatePackageTaxDetail {
  final int taxId;
  final String taxName;
  final double taxPercentage;
  final double taxAmount;

  UpdatePackageTaxDetail({
    required this.taxId,
    required this.taxName,
    required this.taxPercentage,
    required this.taxAmount,
  });

  Map<String, dynamic> toJson() {
    return {
      'taxId': taxId,
      'taxName': taxName,
      'taxPercentage': taxPercentage,
      'taxAmount': taxAmount,
    };
  }

  factory UpdatePackageTaxDetail.fromJson(Map<String, dynamic> json) {
    return UpdatePackageTaxDetail(
      taxId: json['taxId'] ?? 0,
      taxName: json['taxName'] ?? '',
      taxPercentage: (json['taxPercentage'] as num?)?.toDouble() ?? 0.0,
      taxAmount: (json['taxAmount'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class UpdateCustomerDetail {
  final String name;
  final String gender;
  final String email;
  final String mobileNo;
  final String specialRequest;
  final String country;
  final String state;
  final String city;
  final String address;
  final String? dateOfBirth;
  final bool primaryGuest;
  final List<UpdateGuestDocument> guestDocuments;

  UpdateCustomerDetail({
    required this.name,
    required this.gender,
    required this.email,
    required this.mobileNo,
    required this.specialRequest,
    required this.country,
    required this.state,
    required this.city,
    required this.address,
    required this.dateOfBirth,
    required this.primaryGuest,
    required this.guestDocuments,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'gender': gender,
      'email': email,
      'mobileNo': mobileNo,
      'specialRequest': specialRequest,
      'country': country,
      'state': state,
      'city': city,
      'address': address,
      'dateOfBirth': dateOfBirth,
      'primaryGuest': primaryGuest,
      'guestDocuments': guestDocuments.map((doc) => doc.toJson()).toList(),
    };
  }

  factory UpdateCustomerDetail.fromJson(Map<String, dynamic> json) {
    return UpdateCustomerDetail(
      name: json['name'] ?? '',
      gender: json['gender'] ?? '',
      email: json['email'] ?? '',
      mobileNo: json['mobileNo']?.toString() ?? '',
      specialRequest: json['specialRequest'] ?? '',
      country: json['country'] ?? '',
      state: json['state'] ?? '',
      city: json['city'] ?? '',
      address: json['address'] ?? '',
      dateOfBirth: json['dateOfBirth'],
      primaryGuest: json['primaryGuest'] ?? false,
      guestDocuments:
          (json['guestDocuments'] as List<dynamic>?)
              ?.map((doc) => UpdateGuestDocument.fromJson(doc))
              .toList() ??
          [],
    );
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

class UpdateGuestDocument {
  final int guestDocumentId;
  final double? size;
  final String documentType;
  final String idNumber;
  final String? document; // Make this nullable

  UpdateGuestDocument({
    required this.guestDocumentId,
    this.size,
    required this.documentType,
    required this.idNumber,
    this.document, // Now nullable
  });

  Map<String, dynamic> toJson() {
    return {
      'guestDocumentId': guestDocumentId,
      'size': size,
      'documentType': documentType,
      'idNumber': idNumber,
      'document': document,
    };
  }

  factory UpdateGuestDocument.fromJson(Map<String, dynamic> json) {
    return UpdateGuestDocument(
      guestDocumentId: json['guestDocumentId'] ?? 0,
      size: (json['size'] as num?)?.toDouble(),
      documentType: json['documentType'] ?? '',
      idNumber: json['idNumber'] ?? '',
      document: json['document'],
    );
  }
}

class PaymentDetail {
  final double amount;
  final String paymentType;
  final String? otaPaymentStatus;
  final String? paymentReference;

  PaymentDetail({
    required this.amount,
    required this.paymentType,
    this.otaPaymentStatus,
    this.paymentReference,
  });

  Map<String, dynamic> toJson() {
    return {
      'amount': amount,
      'paymentType': paymentType,
      if (otaPaymentStatus != null) 'otaPaymentStatus': otaPaymentStatus,
      if (paymentReference != null) 'paymentReference': paymentReference,
    };
  }

  factory PaymentDetail.fromJson(Map<String, dynamic> json) {
    return PaymentDetail(
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      paymentType: json['paymentType'] ?? '',
      otaPaymentStatus: json['otaPaymentStatus'],
      paymentReference: json['paymentReference'] ?? json['refNo'],
    );
  }
}

