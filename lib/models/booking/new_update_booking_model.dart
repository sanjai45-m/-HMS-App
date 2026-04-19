class NewUpdateBookingModel {
  final int branchId;
  final int totalAdultCount;
  final int totalChildCount;
  final int totalNoOfRooms;
  final int noOfDays;
  final String source;
  final bool isCheckedIn;
  final DateTime checkInDate;
  final DateTime checkOutDate;
  final List<NewUpdateRoomDetail> roomDetails;
  final List<NewUpdateCustomerDetail> customerDetails;
  final double subTotal;
  final double grandTotal;
  final bool isDiscountPercentage;
  final double discount;
  final String specialRequest;
  final double totalPaid;
  final String? bookedBy;
  final String? paymentStatus;
  final List<NewUpdatePaymentDetail>? paymentDetails;
  final String? billTo;
  final int? agentId;
  final String? gstNo;
  final bool isVipGuest;
  final String? razorpayOrderId;
  final String? razorpayPaymentId;
  final String? razorpaySignature;
  final int bookingId;
  final bool status;

  NewUpdateBookingModel({
    required this.branchId,
    required this.totalAdultCount,
    required this.totalChildCount,
    required this.totalNoOfRooms,
    required this.noOfDays,
    required this.source,
    required this.isCheckedIn,
    required this.checkInDate,
    required this.checkOutDate,
    required this.roomDetails,
    required this.customerDetails,
    required this.subTotal,
    required this.grandTotal,
    required this.isDiscountPercentage,
    required this.discount,
    required this.specialRequest,
    required this.totalPaid,
    this.bookedBy,
    this.paymentStatus,
    this.paymentDetails,
    this.billTo,
    this.agentId,
    this.gstNo,
    required this.isVipGuest,
    this.razorpayOrderId,
    this.razorpayPaymentId,
    this.razorpaySignature,
    required this.bookingId,
    required this.status,
  });

  Map<String, dynamic> toJson() {
    return {
      "branchId": branchId,
      "totalAdultCount": totalAdultCount,
      "totalChildCount": totalChildCount,
      "totalNoOfRooms": totalNoOfRooms,
      "noOfDays": noOfDays,
      "source": source,
      "isCheckedIn": isCheckedIn,
      "checkInDate": checkInDate.toIso8601String(),
      "checkOutDate": checkOutDate.toIso8601String(),
      "roomDetails": roomDetails.map((e) => e.toJson()).toList(),
      "customerDetails": customerDetails.map((e) => e.toJson()).toList(),
      "subTotal": subTotal,
      "grandTotal": grandTotal,
      "isDiscountPercentage": isDiscountPercentage,
      "discount": discount,
      "specialRequest": specialRequest,
      "totalPaid": totalPaid,
      "bookedBy": bookedBy,
      "paymentStatus": paymentStatus,
      "paymentDetails": paymentDetails?.map((e) => e.toJson()).toList(),
      "billTo": billTo,
      "agentId": agentId,
      "gstNo": gstNo,
      "isVipGuest": isVipGuest,
      "razorpayOrderId": razorpayOrderId,
      "razorpayPaymentId": razorpayPaymentId,
      "razorpaySignature": razorpaySignature,
      "bookingId": bookingId,
      "status": status,
    };
  }

  factory NewUpdateBookingModel.fromJson(Map<String, dynamic> json) {
    return NewUpdateBookingModel(
      branchId: json["branchId"] ?? 0,
      totalAdultCount: json["totalAdultCount"] ?? 0,
      totalChildCount: json["totalChildCount"] ?? 0,
      totalNoOfRooms: json["totalNoOfRooms"] ?? 0,
      noOfDays: json["noOfDays"] ?? 0,
      source: json["source"] ?? "",
      isCheckedIn: json["isCheckedIn"] ?? false,
      checkInDate: DateTime.parse(json["checkInDate"]),
      checkOutDate: DateTime.parse(json["checkOutDate"]),
      roomDetails: (json["roomDetails"] as List? ?? [])
          .map((e) => NewUpdateRoomDetail.fromJson(e))
          .toList(),
      customerDetails: (json["customerDetails"] as List? ?? [])
          .map((e) => NewUpdateCustomerDetail.fromJson(e))
          .toList(),
      subTotal: (json["subTotal"] ?? 0).toDouble(),
      grandTotal: (json["grandTotal"] ?? 0).toDouble(),
      isDiscountPercentage: json["isDiscountPercentage"] ?? false,
      discount: (json["discount"] ?? 0).toDouble(),
      specialRequest: json["specialRequest"] ?? "",
      totalPaid: (json["totalPaid"] ?? 0).toDouble(),
      bookedBy: json["bookedBy"],
      paymentStatus: json["paymentStatus"],
      paymentDetails: (json["paymentDetails"] as List? ?? [])
          .map((e) => NewUpdatePaymentDetail.fromJson(e))
          .toList(),
      billTo: json["billTo"],
      agentId: json["agentId"],
      gstNo: json["gstNo"],
      isVipGuest: json["isVipGuest"] ?? false,
      razorpayOrderId: json["razorpayOrderId"],
      razorpayPaymentId: json["razorpayPaymentId"],
      razorpaySignature: json["razorpaySignature"],
      bookingId: json["bookingId"] ?? 0,
      status: json["status"] ?? false,
    );
  }
}

class NewUpdateRoomDetail {
  final int bookRoomMapId;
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
  final double? paidwithProperty;
  final double grandTotal;
  final List<NewUpdateRoomTaxDetail> roomTaxDetails;
  final NewUpdateAddOnDetails? addOnDetails;
  final NewUpdatePackageDetail? packageDetail;
  final List<NewUpdateServiceBookingInfo>? serviceDetails;
  final bool checkedIn;
  final bool isAdditionalDiscountPercentage;
  final double? additionalDiscountValue;

  NewUpdateRoomDetail({
    required this.bookRoomMapId,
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
    this.paidwithProperty,
    required this.grandTotal,
    required this.roomTaxDetails,
    this.addOnDetails,
    this.packageDetail,
    this.serviceDetails,
    required this.checkedIn,
    required this.isAdditionalDiscountPercentage,
    this.additionalDiscountValue,
  });

  Map<String, dynamic> toJson() {
    return {
      "bookRoomMapId": bookRoomMapId,
      "roomTypeId": roomTypeId,
      "adultCount": adultCount,
      "childCount": childCount,
      "checkInDate": checkInDate.toIso8601String(),
      "checkOutDate": checkOutDate.toIso8601String(),
      "basePrice": basePrice,
      "roomId": roomId,
      "roomsNo": roomsNo,
      "discountPercentage": discountPercentage,
      "discountAmount": discountAmount,
      "totalPrice": totalPrice,
      "paidwithProperty": paidwithProperty,
      "grandTotal": grandTotal,
      "roomTaxDetails": roomTaxDetails.map((e) => e.toJson()).toList(),
      "addOnDetails": addOnDetails?.toJson(),
      "packageDetail": packageDetail?.toJson(),
      "serviceDetails": serviceDetails?.map((e) => e.toJson()).toList(),
      "checkedIn": checkedIn,
      "isAdditionalDiscountPercentage": isAdditionalDiscountPercentage,
      "additionalDiscountValue": additionalDiscountValue,
    };
  }

  factory NewUpdateRoomDetail.fromJson(Map<String, dynamic> json) {
    return NewUpdateRoomDetail(
      bookRoomMapId: json["bookRoomMapId"] ?? 0,
      roomTypeId: json["roomTypeId"] ?? 0,
      adultCount: json["adultCount"] ?? 0,
      childCount: json["childCount"] ?? 0,
      checkInDate: DateTime.parse(json["checkInDate"]),
      checkOutDate: DateTime.parse(json["checkOutDate"]),
      basePrice: (json["basePrice"] ?? 0).toDouble(),
      roomId: json["roomId"],
      roomsNo: json["roomsNo"],
      discountPercentage: (json["discountPercentage"] ?? 0).toDouble(),
      discountAmount: (json["discountAmount"] ?? 0).toDouble(),
      totalPrice: (json["totalPrice"] ?? 0).toDouble(),
      paidwithProperty: (json["paidwithProperty"] as num?)?.toDouble(),
      roomTaxDetails: (json["roomTaxDetails"] as List? ?? [])
          .map((e) => NewUpdateRoomTaxDetail.fromJson(e))
          .toList(),
      addOnDetails: json["addOnDetails"] != null
          ? NewUpdateAddOnDetails.fromJson(json["addOnDetails"])
          : null,
      packageDetail: json["packageDetail"] != null
          ? NewUpdatePackageDetail.fromJson(json["packageDetail"])
          : null,
      serviceDetails: (json["serviceDetails"] as List? ?? [])
          .map((e) => NewUpdateServiceBookingInfo.fromJson(e))
          .toList(),
      checkedIn: json["checkedIn"] ?? false,
      isAdditionalDiscountPercentage:
          json["isAdditionalDiscountPercentage"] ?? false,
      additionalDiscountValue: (json["additionalDiscountValue"] as num?)
          ?.toDouble(),
      grandTotal: (json["grandTotal"] ?? 0).toDouble(),
    );
  }
}

class NewUpdateRoomTaxDetail {
  final int taxId;
  final String taxName;
  final double taxPercentage;
  final double taxAmount;

  NewUpdateRoomTaxDetail({
    required this.taxId,
    required this.taxName,
    required this.taxPercentage,
    required this.taxAmount,
  });

  Map<String, dynamic> toJson() => {
    'taxId': taxId,
    'taxName': taxName,
    'taxPercentage': taxPercentage,
    'taxAmount': taxAmount,
  };

  factory NewUpdateRoomTaxDetail.fromJson(Map<String, dynamic> json) {
    return NewUpdateRoomTaxDetail(
      taxId: json['taxId'] ?? 0,
      taxName: json['taxName'] ?? '',
      taxPercentage: (json['taxPercentage'] as num?)?.toDouble() ?? 0.0,
      taxAmount: (json['taxAmount'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class NewUpdateAddOnDetails {
  final int? bookingAddOnMapId;
  final int addOnId;
  final double basePrice;
  final double totalPrice;
  final List<NewUpdateAddOnTaxDetail> addOnTaxDetails;

  NewUpdateAddOnDetails({
    this.bookingAddOnMapId,
    required this.addOnId,
    required this.basePrice,
    required this.totalPrice,
    required this.addOnTaxDetails,
  });

  Map<String, dynamic> toJson() => {
    'bookingAddOnMapId': bookingAddOnMapId,
    'addOnId': addOnId,
    'basePrice': basePrice,
    'totalPrice': totalPrice,
    'addOnTaxDetails': addOnTaxDetails.map((e) => e.toJson()).toList(),
  };

  factory NewUpdateAddOnDetails.fromJson(Map<String, dynamic> json) {
    return NewUpdateAddOnDetails(
      bookingAddOnMapId: json['bookingAddOnMapId'] ?? 0,
      addOnId: json['addOnId'] ?? 0,
      basePrice: (json['basePrice'] as num?)?.toDouble() ?? 0.0,
      totalPrice: (json['totalPrice'] as num?)?.toDouble() ?? 0.0,
      addOnTaxDetails: (json['addOnTaxDetails'] as List? ?? [])
          .map((e) => NewUpdateAddOnTaxDetail.fromJson(e))
          .toList(),
    );
  }
}

class NewUpdateAddOnTaxDetail {
  final int taxId;
  final String taxName;
  final double taxPercentage;
  final double taxAmount;

  NewUpdateAddOnTaxDetail({
    required this.taxId,
    required this.taxName,
    required this.taxPercentage,
    required this.taxAmount,
  });

  Map<String, dynamic> toJson() => {
    'taxId': taxId,
    'taxName': taxName,
    'taxPercentage': taxPercentage,
    'taxAmount': taxAmount,
  };

  factory NewUpdateAddOnTaxDetail.fromJson(Map<String, dynamic> json) {
    return NewUpdateAddOnTaxDetail(
      taxId: json['taxId'] ?? 0,
      taxName: json['taxName'] ?? '',
      taxPercentage: (json['taxPercentage'] as num?)?.toDouble() ?? 0.0,
      taxAmount: (json['taxAmount'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class NewUpdatePackageDetail {
  final int bookingPackageMapId;
  final int packageId;
  final int totalNoOfPerson;
  final double discountPercentage;
  final double discountPrice;
  final double basePrice;
  final double totalPrice;
  final List<NewUpdatePackageTaxDetail> packageTaxDetails;

  NewUpdatePackageDetail({
    required this.bookingPackageMapId,
    required this.packageId,
    required this.totalNoOfPerson,
    required this.discountPercentage,
    required this.discountPrice,
    required this.basePrice,
    required this.totalPrice,
    required this.packageTaxDetails,
  });

  Map<String, dynamic> toJson() => {
    'bookingPackageMapId': bookingPackageMapId,
    'packageId': packageId,
    'totalNoOfPerson': totalNoOfPerson,
    'discountPercentage': discountPercentage,
    'discountPrice': discountPrice,
    'basePrice': basePrice,
    'totalPrice': totalPrice,
    'packageTaxDetails': packageTaxDetails.map((e) => e.toJson()).toList(),
  };

  factory NewUpdatePackageDetail.fromJson(Map<String, dynamic> json) {
    return NewUpdatePackageDetail(
      bookingPackageMapId: json['bookingPackageMapId'] ?? 0,
      packageId: json['packageId'] ?? 0,
      totalNoOfPerson: json['totalNoOfPerson'] ?? 0,
      discountPercentage:
          (json['discountPercentage'] as num?)?.toDouble() ?? 0.0,
      discountPrice: (json['discountPrice'] as num?)?.toDouble() ?? 0.0,
      basePrice: (json['basePrice'] as num?)?.toDouble() ?? 0.0,
      totalPrice: (json['totalPrice'] as num?)?.toDouble() ?? 0.0,
      packageTaxDetails: (json['packageTaxDetails'] as List? ?? [])
          .map((e) => NewUpdatePackageTaxDetail.fromJson(e))
          .toList(),
    );
  }
}

class NewUpdatePackageTaxDetail {
  final int taxId;
  final String taxName;
  final double taxPercentage;
  final double taxAmount;

  NewUpdatePackageTaxDetail({
    required this.taxId,
    required this.taxName,
    required this.taxPercentage,
    required this.taxAmount,
  });

  Map<String, dynamic> toJson() => {
    'taxId': taxId,
    'taxName': taxName,
    'taxPercentage': taxPercentage,
    'taxAmount': taxAmount,
  };

  factory NewUpdatePackageTaxDetail.fromJson(Map<String, dynamic> json) {
    return NewUpdatePackageTaxDetail(
      taxId: json['taxId'] ?? 0,
      taxName: json['taxName'] ?? '',
      taxPercentage: (json['taxPercentage'] as num?)?.toDouble() ?? 0.0,
      taxAmount: (json['taxAmount'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class NewUpdateCustomerDetail {
  final int guestDetailId;
  final int? customerId;
  final int bookRoomMapId;
  final int bookingId;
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
  final String? guestSignature;
  final bool primaryGuest;
  final List<NewUpdateGuestDocument> guestDocuments;
  final List<int> documentIdsToDelete;

  NewUpdateCustomerDetail({
    required this.guestDetailId,
    this.customerId,
    required this.bookRoomMapId,
    required this.bookingId,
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
    this.guestSignature,
    required this.primaryGuest,
    required this.guestDocuments,
    required this.documentIdsToDelete,
  });

  factory NewUpdateCustomerDetail.fromJson(Map<String, dynamic> json) {
    return NewUpdateCustomerDetail(
      guestDetailId: json["guestDetailId"] ?? 0,
      customerId: json["customerId"],
      bookRoomMapId: json["bookRoomMapId"] ?? 0,
      bookingId: json["bookingId"] ?? 0,
      name: json["name"] ?? "",
      gender: json["gender"] ?? "",
      email: json["email"] ?? "",
      mobileNo: json["mobileNo"].toString(),
      specialRequest: json["specialRequest"] ?? "",
      country: json["country"] ?? "",
      state: json["state"] ?? "",
      city: json["city"] ?? "",
      address: json["address"] ?? "",
      dateOfBirth: json["dateOfBirth"],
      guestSignature: json["guestSignature"],
      primaryGuest: json["primaryGuest"] ?? false,
      guestDocuments: (json["guestDocuments"] as List? ?? [])
          .map((e) => NewUpdateGuestDocument.fromJson(e))
          .toList(),
      documentIdsToDelete: (json["documentIdsToDelete"] as List? ?? [])
          .map((e) => e as int)
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    "guestDetailId": guestDetailId,
    "customerId": customerId,
    "bookRoomMapId": bookRoomMapId,
    "bookingId": bookingId,
    "name": name,
    "gender": gender,
    "email": email,
    "mobileNo": mobileNo,
    "specialRequest": specialRequest,
    "country": country,
    "state": state,
    "city": city,
    "address": address,
    "dateOfBirth": dateOfBirth,
    "guestSignature": guestSignature,
    "primaryGuest": primaryGuest,
    "guestDocuments": guestDocuments.map((e) => e.toJson()).toList(),
    "documentIdsToDelete": documentIdsToDelete,
  };
}

class NewUpdateServiceBookingInfo {
  final int? bookingServiceMapId;
  final int serviceId;
  final int quantity;
  final double basePrice;
  final double totalPrice;
  final List<NewUpdateServiceTaxInfo> serviceTaxDetails;

  NewUpdateServiceBookingInfo({
    this.bookingServiceMapId,
    required this.serviceId,
    required this.quantity,
    required this.basePrice,
    required this.totalPrice,
    required this.serviceTaxDetails,
  });

  factory NewUpdateServiceBookingInfo.fromJson(Map<String, dynamic> json) {
    return NewUpdateServiceBookingInfo(
      bookingServiceMapId: json['bookingServiceMapId'],
      serviceId: json['serviceId'] ?? 0,
      quantity: json['quantity'] ?? 0,
      basePrice: (json['basePrice'] ?? 0).toDouble(),
      totalPrice: (json['totalPrice'] ?? 0).toDouble(),
      serviceTaxDetails: (json['serviceTaxDetails'] as List? ?? [])
          .map((e) => NewUpdateServiceTaxInfo.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    if (bookingServiceMapId != null) 'bookingServiceMapId': bookingServiceMapId,
    'serviceId': serviceId,
    'quantity': quantity,
    'basePrice': basePrice,
    'totalPrice': totalPrice,
    'serviceTaxDetails': serviceTaxDetails.map((e) => e.toJson()).toList(),
  };
}

class NewUpdateServiceTaxInfo {
  final int taxId;
  final String taxName;
  final double taxPercentage;
  final double taxAmount;

  NewUpdateServiceTaxInfo({
    required this.taxId,
    required this.taxName,
    required this.taxPercentage,
    required this.taxAmount,
  });

  factory NewUpdateServiceTaxInfo.fromJson(Map<String, dynamic> json) {
    return NewUpdateServiceTaxInfo(
      taxId: json['taxId'] ?? 0,
      taxName: json['taxName'] ?? '',
      taxPercentage: (json['taxPercentage'] ?? 0).toDouble(),
      taxAmount: (json['taxAmount'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
    'taxId': taxId,
    'taxName': taxName,
    'taxPercentage': taxPercentage,
    'taxAmount': taxAmount,
  };
}

class NewUpdateGuestDocument {
  final int guestDocumentId;
  final double? size;
  final String documentType;
  final String idNumber;
  final String? document;
  final String? paymentReference;

  NewUpdateGuestDocument({
    required this.guestDocumentId,
    this.size,
    required this.documentType,
    required this.idNumber,
    this.document,
    this.paymentReference,
  });

  factory NewUpdateGuestDocument.fromJson(Map<String, dynamic> json) {
    return NewUpdateGuestDocument(
      guestDocumentId: json["guestDocumentId"] ?? 0,
      size: (json["size"] as num?)?.toDouble(),
      documentType: json["documentType"] ?? "",
      idNumber: json["idNumber"] ?? "",
      document: json["document"],
      paymentReference: json["paymentReference"],
    );
  }

  Map<String, dynamic> toJson() => {
    "guestDocumentId": guestDocumentId,
    "size": size,
    "documentType": documentType,
    "idNumber": idNumber,
    "document": document,
    "paymentReference": paymentReference,
  };
}

class NewUpdatePaymentDetail {
  final int? bankAccountId;
  final double amount;
  final String paymentType;
  final String? otaPaymentStatus;
  final String? paymentReference;
  final double? paidwithProperty;

  NewUpdatePaymentDetail({
    this.bankAccountId,
    required this.amount,
    required this.paymentType,
    this.otaPaymentStatus,
    this.paymentReference,
    this.paidwithProperty,
  });

  Map<String, dynamic> toJson() => {
    if (bankAccountId != null) 'accountId': bankAccountId,
    'amount': amount,
    'paymentType': paymentType,
    if (paymentReference != null) 'paymentReference': paymentReference,
    if (otaPaymentStatus != null) 'otaPaymentStatus': otaPaymentStatus,
    if (paidwithProperty != null) 'paidwithProperty': paidwithProperty,
  };

  factory NewUpdatePaymentDetail.fromJson(Map<String, dynamic> json) {
    return NewUpdatePaymentDetail(
      bankAccountId: json['accountId'],
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      paymentType: json['paymentType'] ?? '',
      otaPaymentStatus: json['otaPaymentStatus'],
      paymentReference: json['paymentReference'],
      paidwithProperty: (json['paidwithProperty'] as num?)?.toDouble(),
    );
  }
}
