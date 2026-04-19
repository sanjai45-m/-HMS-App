class BookingModel {
  final int branchId;
  final int totalAdultCount;
  final int totalChildCount;
  final int totalNoOfRooms;
  final int noOfDays;
  final bool isCheckedIn;
  final String source;
  final String checkInDate;
  final String checkOutDate;
  final List<RoomDetail> roomDetails;
  final List<CustomerDetail> customerDetails;
  final double subTotal;
  final double grandTotal;
  final double discount;
  final bool isDiscountPercentage;
  final String specialRequest;
  final double totalPaid;
  final String bookedBy;
  final String paymentStatus;
  final List<PaymentDetail> paymentDetails;
  final bool isVipGuest;
  final String billTo;
  final int? agentId;
  final String gstNo;

  BookingModel({
    required this.branchId,
    required this.totalAdultCount,
    required this.totalChildCount,
    required this.totalNoOfRooms,
    required this.noOfDays,
    required this.isCheckedIn,
    required this.source,
    required this.checkInDate,
    required this.checkOutDate,
    required this.roomDetails,
    required this.customerDetails,
    required this.subTotal,
    required this.grandTotal,
    required this.discount,
    required this.isDiscountPercentage,
    required this.specialRequest,
    required this.totalPaid,
    required this.bookedBy,
    required this.paymentStatus,
    required this.paymentDetails,
    required this.isVipGuest,
    required this.billTo,
    this.agentId,
    required this.gstNo,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      branchId: json['branchId'],
      totalAdultCount: json['totalAdultCount'],
      totalChildCount: json['totalChildCount'],
      totalNoOfRooms: json['totalNoOfRooms'],
      noOfDays: json['noOfDays'],
      isCheckedIn: json['isCheckedIn'],
      source: json['source'],
      checkInDate: json['checkInDate'],
      checkOutDate: json['checkOutDate'],
      roomDetails: (json['roomDetails'] as List<dynamic>)
          .map((e) => RoomDetail.fromJson(e))
          .toList(),
      customerDetails: (json['customerDetails'] as List<dynamic>)
          .map((e) => CustomerDetail.fromJson(e))
          .toList(),
      subTotal: (json['subTotal'] as num).toDouble(),
      grandTotal: (json['grandTotal'] as num).toDouble(),
      discount: (json['discount'] as num).toDouble(),
      specialRequest: json['specialRequest'],
      totalPaid: (json['totalPaid'] as num).toDouble(),
      bookedBy: json['bookedBy'],
      paymentStatus: json['paymentStatus'],
      paymentDetails: (json['paymentDetails'] as List<dynamic>)
          .map((e) => PaymentDetail.fromJson(e))
          .toList(),
      isVipGuest: json['isVipGuest'],
      billTo: json['billTo'],
      gstNo: json['gstNo'],
      agentId: json['agentId'],
      isDiscountPercentage: json['isDiscountPercentage'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "branchId": branchId,
      "totalAdultCount": totalAdultCount,
      "totalChildCount": totalChildCount,
      "totalNoOfRooms": totalNoOfRooms,
      "noOfDays": noOfDays,
      "isCheckedIn": isCheckedIn,
      "source": source,
      "checkInDate": checkInDate,
      "checkOutDate": checkOutDate,
      "roomDetails": roomDetails.map((e) => e.toJson()).toList(),
      "customerDetails": customerDetails.map((e) => e.toJson()).toList(),
      "subTotal": subTotal,
      "grandTotal": grandTotal,
      "discount": discount,
      "specialRequest": specialRequest,
      "totalPaid": totalPaid,
      "bookedBy": bookedBy,
      "paymentStatus": paymentStatus,
      "paymentDetails": paymentDetails.map((e) => e.toJson()).toList(),
      "isVipGuest": isVipGuest,
      "billTo": billTo,
      "agentId": agentId,
      "gstNo": gstNo,
      "isDiscountPercentage": isDiscountPercentage,
    };
  }
}

class PaymentDetail {
  final double amount;
  final String paymentType;
  final String? otaPaymentStatus;
  final String? paymentReference;
  final int? accountId;
  final double? paidwithProperty;

  PaymentDetail({
    required this.amount,
    required this.paymentType,
    this.otaPaymentStatus,
    this.paymentReference,
    this.accountId,
    this.paidwithProperty,
  });

  Map<String, dynamic> toJson() {
    return {
      'amount': amount,
      'paymentType': paymentType,
      if (otaPaymentStatus != null) 'otaPaymentStatus': otaPaymentStatus,
      if (paymentReference != null) 'paymentReference': paymentReference,
      if (accountId != null) 'accountId': accountId,
      if (paidwithProperty != null) 'paidwithProperty': paidwithProperty,
    };
  }

  factory PaymentDetail.fromJson(Map<String, dynamic> json) {
    return PaymentDetail(
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      paymentType: json['paymentType'] ?? '',
      otaPaymentStatus: json['otaPaymentStatus'],
      paymentReference: json['paymentReference'] ?? json['refNo'],
      accountId: json['accountId'],
      paidwithProperty: json['paidwithProperty'],
    );
  }
}

class RoomDetail {
  final int roomTypeId;
  final int adultCount;
  final int childCount;
  final String checkInDate;
  final String checkOutDate;
  final double basePrice;
  final double grandTotal;
  final int? roomId;
  final String? roomsNo;
  final double discountPercentage;
  final double discountAmount;
  final double totalPrice;
  final List<RoomTaxDetail> roomTaxDetails;
  final AddOnDetails? addOnDetails;
  final PackageDetail? packageDetail;
  final List<ServiceDetail> serviceDetails;
  final bool checkedIn;
  final bool isAdditionalDiscountPercentage;
  final double additionalDiscountValue;
  final double? paidwithProperty;

  RoomDetail({
    required this.roomTypeId,
    required this.adultCount,
    required this.childCount,
    required this.checkInDate,
    required this.checkOutDate,
    required this.basePrice,
    required this.grandTotal,
    this.roomId,
    this.roomsNo,
    required this.discountPercentage,
    required this.discountAmount,
    required this.totalPrice,
    required this.roomTaxDetails,
    this.addOnDetails,
    this.packageDetail,
    required this.serviceDetails,
    required this.checkedIn,
    required this.isAdditionalDiscountPercentage,
    required this.additionalDiscountValue,
    this.paidwithProperty,
  });

  factory RoomDetail.fromJson(Map<String, dynamic> json) {
    return RoomDetail(
      roomTypeId: json['roomTypeId'],
      adultCount: json['adultCount'],
      childCount: json['childCount'],
      checkInDate: json['checkInDate'],
      checkOutDate: json['checkOutDate'],
      basePrice: (json['basePrice'] as num).toDouble(),
      grandTotal: (json['grandTotal'] as num).toDouble(),
      roomId: json['roomId'],
      roomsNo: json['roomsNo'],
      discountPercentage: (json['discountPercentage'] as num).toDouble(),
      discountAmount: (json['discountAmount'] as num).toDouble(),
      totalPrice: (json['totalPrice'] as num).toDouble(),
      roomTaxDetails: (json['roomTaxDetails'] as List<dynamic>)
          .map((e) => RoomTaxDetail.fromJson(e))
          .toList(),
      addOnDetails: json['addOnDetails'] != null
          ? AddOnDetails.fromJson(json['addOnDetails'])
          : null,
      packageDetail: json['packageDetail'] != null
          ? PackageDetail.fromJson(json['packageDetail'])
          : null,
      serviceDetails: (json['serviceDetails'] as List<dynamic>)
          .map((e) => ServiceDetail.fromJson(e))
          .toList(),
      checkedIn: json['checkedIn'],
      isAdditionalDiscountPercentage: json['isAdditionalDiscountPercentage'],
      additionalDiscountValue: (json['additionalDiscountValue'] as num)
          .toDouble(),
      paidwithProperty: json['paidwithProperty'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "roomTypeId": roomTypeId,
      "adultCount": adultCount,
      "childCount": childCount,
      "checkInDate": checkInDate,
      "checkOutDate": checkOutDate,
      "basePrice": basePrice,
      "grandTotal": grandTotal,
      "roomId": roomId,
      "roomsNo": roomsNo,
      "discountPercentage": discountPercentage,
      "discountAmount": discountAmount,
      "totalPrice": totalPrice,
      "roomTaxDetails": roomTaxDetails.map((e) => e.toJson()).toList(),
      if (addOnDetails != null) "addOnDetails": addOnDetails!.toJson(),
      if (packageDetail != null) "packageDetail": packageDetail!.toJson(),
      "serviceDetails": serviceDetails.map((e) => e.toJson()).toList(),

      "checkedIn": checkedIn,
      "isAdditionalDiscountPercentage": isAdditionalDiscountPercentage,
      "additionalDiscountValue": additionalDiscountValue,
      if (paidwithProperty != null) "paidwithProperty": paidwithProperty,
    };
  }
}

class ServiceDetail {
  final int? bookingServiceMapId;
  final int serviceId;
  final int quantity;
  final double basePrice;
  final double totalPrice;
  final List<ServiceTaxDetail> serviceTaxDetails;

  ServiceDetail({
    this.bookingServiceMapId,
    required this.serviceId,
    required this.quantity,
    required this.basePrice,
    required this.totalPrice,
    required this.serviceTaxDetails,
  });

  factory ServiceDetail.fromJson(Map<String, dynamic> json) {
    return ServiceDetail(
      bookingServiceMapId: json['bookingServiceMapId'],
      serviceId: json['serviceId'],
      quantity: json['quantity'],
      basePrice: (json['basePrice'] as num).toDouble(),
      totalPrice: (json['totalPrice'] as num).toDouble(),
      serviceTaxDetails: (json['serviceTaxDetails'] as List<dynamic>)
          .map((e) => ServiceTaxDetail.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "bookingServiceMapId": bookingServiceMapId,
      "serviceId": serviceId,
      "quantity": quantity,
      "basePrice": basePrice,
      "totalPrice": totalPrice,
      "serviceTaxDetails": serviceTaxDetails.map((e) => e.toJson()).toList(),
    };
  }
}

class ServiceTaxDetail {
  final int taxId;
  final String taxName;
  final double taxPercentage;
  final double taxAmount;

  ServiceTaxDetail({
    required this.taxId,
    required this.taxName,
    required this.taxPercentage,
    required this.taxAmount,
  });

  factory ServiceTaxDetail.fromJson(Map<String, dynamic> json) {
    return ServiceTaxDetail(
      taxId: json['taxId'],
      taxName: json['taxName'],
      taxPercentage: (json['taxPercentage'] as num).toDouble(),
      taxAmount: (json['taxAmount'] as num).toDouble(),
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

class RoomTaxDetail {
  final int taxId;
  final String taxName;
  final double taxPercentage;
  final double taxAmount;

  RoomTaxDetail({
    required this.taxId,
    required this.taxName,
    required this.taxPercentage,
    required this.taxAmount,
  });

  factory RoomTaxDetail.fromJson(Map<String, dynamic> json) {
    return RoomTaxDetail(
      taxId: json['taxId'],
      taxName: json['taxName'],
      taxPercentage: (json['taxPercentage'] as num).toDouble(),
      taxAmount: (json['taxAmount'] as num).toDouble(),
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

class AddOnDetails {
  final int addOnId;
  final double basePrice;
  final double totalPrice;
  final List<AddOnTaxDetail> addOnTaxDetails;

  AddOnDetails({
    required this.addOnId,
    required this.basePrice,
    required this.totalPrice,
    required this.addOnTaxDetails,
  });

  factory AddOnDetails.fromJson(Map<String, dynamic> json) {
    return AddOnDetails(
      addOnId: json['addOnId'],
      basePrice: (json['basePrice'] as num).toDouble(),
      totalPrice: (json['totalPrice'] as num).toDouble(),
      addOnTaxDetails: (json['addOnTaxDetails'] as List<dynamic>)
          .map((e) => AddOnTaxDetail.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "addOnId": addOnId,
      "basePrice": basePrice,
      "totalPrice": totalPrice,
      "addOnTaxDetails": addOnTaxDetails.map((e) => e.toJson()).toList(),
    };
  }
}

class AddOnTaxDetail {
  final int taxId;
  final String taxName;
  final double taxPercentage;
  final double taxAmount;

  AddOnTaxDetail({
    required this.taxId,
    required this.taxName,
    required this.taxPercentage,
    required this.taxAmount,
  });

  factory AddOnTaxDetail.fromJson(Map<String, dynamic> json) {
    return AddOnTaxDetail(
      taxId: json['taxId'],
      taxName: json['taxName'],
      taxPercentage: (json['taxPercentage'] as num).toDouble(),
      taxAmount: (json['taxAmount'] as num).toDouble(),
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

class PackageDetail {
  final int packageId;
  final int totalNoOfPerson;
  final double discountPercentage;
  final double discountPrice;
  final double basePrice;
  final double totalPrice;
  final List<PackageTaxDetail> packageTaxDetails;

  PackageDetail({
    required this.packageId,
    required this.totalNoOfPerson,
    required this.discountPercentage,
    required this.discountPrice,
    required this.basePrice,
    required this.totalPrice,
    required this.packageTaxDetails,
  });

  factory PackageDetail.fromJson(Map<String, dynamic> json) {
    return PackageDetail(
      packageId: json['packageId'],
      totalNoOfPerson: json['totalNoOfPerson'],
      discountPercentage: (json['discountPercentage'] as num).toDouble(),
      discountPrice: (json['discountPrice'] as num).toDouble(),
      basePrice: (json['basePrice'] as num).toDouble(),
      totalPrice: (json['totalPrice'] as num).toDouble(),
      packageTaxDetails: (json['packageTaxDetails'] as List<dynamic>)
          .map((e) => PackageTaxDetail.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "packageId": packageId,
      "totalNoOfPerson": totalNoOfPerson,
      "discountPercentage": discountPercentage,
      "discountPrice": discountPrice,
      "basePrice": basePrice,
      "totalPrice": totalPrice,
      "packageTaxDetails": packageTaxDetails.map((e) => e.toJson()).toList(),
    };
  }
}

class PackageTaxDetail {
  final int taxId;
  final String taxName;
  final double taxPercentage;
  final double taxAmount;

  PackageTaxDetail({
    required this.taxId,
    required this.taxName,
    required this.taxPercentage,
    required this.taxAmount,
  });

  factory PackageTaxDetail.fromJson(Map<String, dynamic> json) {
    return PackageTaxDetail(
      taxId: json['taxId'],
      taxName: json['taxName'],
      taxPercentage: (json['taxPercentage'] as num).toDouble(),
      taxAmount: (json['taxAmount'] as num).toDouble(),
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

class CustomerDetail {
  final int? customerId;
  final int? bookRoomMapId;
  final String name;
  final String gender;
  final String email;
  final int mobileNo;
  final String specialRequest;
  final String country;
  final String state;
  final String city;
  final String address;
  final String? guestSignature;
  final String? dateOfBirth;
  final bool primaryGuest;
  final List<GuestDocument> guestDocuments;

  CustomerDetail({
    this.customerId,
    this.bookRoomMapId,
    required this.name,
    required this.gender,
    required this.email,
    required this.mobileNo,
    required this.specialRequest,
    required this.country,
    required this.state,
    required this.city,
    required this.address,
    this.guestSignature,
    required this.dateOfBirth,
    required this.primaryGuest,
    required this.guestDocuments,
  });

  factory CustomerDetail.fromJson(Map<String, dynamic> json) {
    return CustomerDetail(
      customerId: json['customerId'],
      bookRoomMapId: json['bookRoomMapId'],
      name: json['name'],
      gender: json['gender'],
      email: json['email'],
      mobileNo: json['mobileNo'],
      specialRequest: json['specialRequest'],
      country: json['country'],
      state: json['state'],
      city: json['city'],
      address: json['address'],
      guestSignature: json['guestSignature'],
      dateOfBirth: json['dateOfBirth'],
      primaryGuest: json['primaryGuest'],
      guestDocuments: (json['guestDocuments'] as List<dynamic>)
          .map((e) => GuestDocument.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "customerId": customerId,
      "name": name,
      "gender": gender,
      "email": email,
      "mobileNo": mobileNo,
      "specialRequest": specialRequest,
      "country": country,
      "state": state,
      "city": city,
      "address": address,
      "guestSignature": guestSignature,
      "dateOfBirth": dateOfBirth,
      "primaryGuest": primaryGuest,
      "guestDocuments": guestDocuments.map((e) => e.toJson()).toList(),
    };
  }
}

class GuestDocument {
  final int? guestDocumentId;
  final double? size;
  final String documentType;
  final String idNumber;
  final String document;

  GuestDocument({
    this.guestDocumentId,
    this.size,
    required this.documentType,
    required this.idNumber,
    required this.document,
  });

  factory GuestDocument.fromJson(Map<String, dynamic> json) {
    return GuestDocument(
      guestDocumentId: json['guestDocumentId'],
      size: (json['size'] as num).toDouble(),
      documentType: json['documentType'],
      idNumber: json['idNumber'],
      document: json['document'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "guestDocumentId": guestDocumentId,
      "size": size,
      "documentType": documentType,
      "idNumber": idNumber,
      "document": document,
    };
  }
}
