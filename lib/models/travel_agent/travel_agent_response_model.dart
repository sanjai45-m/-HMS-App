// payroll/travel_agent/travel_agent_response_model.dart
class TravelAgentResponse {
  final String message;
  final List<TravelAgentItem> data;
  final Pagination pagination;

  TravelAgentResponse({
    required this.message,
    required this.data,
    required this.pagination,
  });

  factory TravelAgentResponse.fromJson(Map<String, dynamic> json) {
    return TravelAgentResponse(
      message: json['message'] ?? '',
      data:
          (json['data'] as List<dynamic>?)
              ?.map((item) => TravelAgentItem.fromJson(item))
              .toList() ??
          [],
      pagination: Pagination.fromJson(json['pagination'] ?? {}),
    );
  }
}

class TravelAgentItem {
  final int id;
  final String agentName;
  final String agentType;
  final String contactPersonName;
  final String contactNumber;
  final String? alternateNumber;
  final String address;
  final String commissionType;
  final double commissionValue;
  final String commissionAppliedOn;
  final String billingCycle;
  final String settlementType;
  final double creditLimit;
  final String paymentTerms;
  final bool status;
  final String createdDate;
  final int totalBookings;
  final double commissionEarned;
  final double pendingPayment;
  final String lastBooking;
  final List<Booking> bookings;

  TravelAgentItem({
    required this.id,
    required this.agentName,
    required this.agentType,
    required this.contactPersonName,
    required this.contactNumber,
    this.alternateNumber,
    required this.address,
    required this.commissionType,
    required this.commissionValue,
    required this.commissionAppliedOn,
    required this.billingCycle,
    required this.settlementType,
    required this.creditLimit,
    required this.paymentTerms,
    required this.status,
    required this.createdDate,
    required this.totalBookings,
    required this.commissionEarned,
    required this.pendingPayment,
    required this.lastBooking,
    required this.bookings,
  });

  factory TravelAgentItem.fromJson(Map<String, dynamic> json) {
    return TravelAgentItem(
      id: json['id'] ?? 0,
      agentName: json['agentName'] ?? '',
      agentType: json['agentType'] ?? '',
      contactPersonName: json['contactPersonName'] ?? '',
      contactNumber: json['contactNumber']?.toString() ?? '',
      alternateNumber: json['alternateNumber']?.toString(),
      address: json['address'] ?? '',
      commissionType: json['commissionType'] ?? '',
      commissionValue: (json['commissionValue'] as num?)?.toDouble() ?? 0.0,
      commissionAppliedOn: json['commissionAppliedOn'] ?? '',
      billingCycle: json['billingCycle'] ?? '',
      settlementType: json['settlementType'] ?? '',
      creditLimit: (json['creditLimit'] as num?)?.toDouble() ?? 0.0,
      paymentTerms: json['paymentTerms'] ?? '',
      status: json['status'] ?? false,
      createdDate: json['createdDate'] ?? '',
      totalBookings: json['totalBookings'] ?? 0,
      commissionEarned: (json['commissionEarned'] as num?)?.toDouble() ?? 0.0,
      pendingPayment: (json['pendingPayment'] as num?)?.toDouble() ?? 0.0,
      lastBooking: json['lastBooking'] ?? 'No bookings',
      bookings:
          (json['bookings'] as List<dynamic>?)
              ?.map((booking) => Booking.fromJson(booking))
              .toList() ??
          [],
    );
  }

  String get commissionDisplayText {
    return commissionType == 'Percentage'
        ? '${commissionValue}%'
        : '₹${commissionValue.toStringAsFixed(2)}';
  }
}

class Booking {
  final int bookingId;
  final int organizationId;
  final String? organizationName;
  final String bookingCode;
  final int branchId;
  final String branchName;
  final DateTime checkInDate;
  final DateTime checkOutDate;
  final int adultCount;
  final int childCount;
  final int noOfDays;
  final int totalNoOfRoom;
  final int bookingStatusId;
  final String bookingStatus;
  final String source;
  final int agentId;
  final String agentName;
  final String gstNo;
  final String bookedBy;
  final String? paymentType;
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
  final List<RoomDetail> roomDetails;
  final List<CustomerDetail> customerDetails;
  final List<PaymentDetail> paymentDetails;

  Booking({
    required this.bookingId,
    required this.organizationId,
    this.organizationName,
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
    required this.agentId,
    required this.agentName,
    required this.gstNo,
    required this.bookedBy,
    this.paymentType,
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
    required this.roomDetails,
    required this.customerDetails,
    required this.paymentDetails,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      bookingId: json['bookingId'] ?? 0,
      organizationId: json['organizationId'] ?? 0,
      organizationName: json['organizationName'],
      bookingCode: json['bookingCode'] ?? '',
      branchId: json['branchId'] ?? 0,
      branchName: json['branchName'] ?? '',
      checkInDate: DateTime.parse(
        json['checkInDate'] ?? DateTime.now().toString(),
      ),
      checkOutDate: DateTime.parse(
        json['checkOutDate'] ?? DateTime.now().toString(),
      ),
      adultCount: json['adultCount'] ?? 0,
      childCount: json['childCount'] ?? 0,
      noOfDays: json['noOfDays'] ?? 0,
      totalNoOfRoom: json['totalNoOfRoom'] ?? 0,
      bookingStatusId: json['bookingStatusId'] ?? 0,
      bookingStatus: json['bookingStatus'] ?? '',
      source: json['source'] ?? '',
      agentId: json['agentId'] ?? 0,
      agentName: json['agentName'] ?? '',
      gstNo: json['gstNo'] ?? '',
      bookedBy: json['bookedBy'] ?? '',
      paymentType: json['paymentType'],
      paymentStatus: json['paymentStatus'] ?? '',
      billTo: json['billTo'] ?? '',
      specialRequest: json['specialRequest'] ?? '',
      subTotal: (json['subTotal'] as num?)?.toDouble() ?? 0.0,
      isDiscountPercentage: json['isDiscountPercentage'] ?? false,
      isVipGuest: json['isVipGuest'] ?? false,
      discount: (json['discount'] as num?)?.toDouble() ?? 0.0,
      grandTotal: (json['grandTotal'] as num?)?.toDouble() ?? 0.0,
      totalPaidAmount: (json['totalPaidAmount'] as num?)?.toDouble() ?? 0.0,
      bookedDate: DateTime.parse(
        json['bookedDate'] ?? DateTime.now().toString(),
      ),
      roomDetails:
          (json['roomDetails'] as List<dynamic>?)
              ?.map((room) => RoomDetail.fromJson(room))
              .toList() ??
          [],
      customerDetails:
          (json['customerDetails'] as List<dynamic>?)
              ?.map((customer) => CustomerDetail.fromJson(customer))
              .toList() ??
          [],
      paymentDetails:
          (json['paymentDetails'] as List<dynamic>?)
              ?.map((payment) => PaymentDetail.fromJson(payment))
              .toList() ??
          [],
    );
  }
}

class RoomDetail {
  final int bookRoomMapId;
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
  final double basePrice;
  final double discountPercentage;
  final double discountPrice;
  final bool isAdditionalDiscountPercentage;
  final double additionalDiscountValue;
  final double totalPrice;
  final double grandTotal;
  final List<TaxDetail> taxes;
  final List<dynamic> addOnDetails;
  final List<dynamic> packageDetails;
  final List<dynamic> serviceDetails;
  final List<dynamic> roomTypeImages;
  final List<dynamic> orderDetails;

  RoomDetail({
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
    required this.isAdditionalDiscountPercentage,
    required this.additionalDiscountValue,
    required this.totalPrice,
    required this.grandTotal,
    required this.taxes,
    required this.addOnDetails,
    required this.packageDetails,
    required this.serviceDetails,
    required this.roomTypeImages,
    required this.orderDetails,
  });

  factory RoomDetail.fromJson(Map<String, dynamic> json) {
    return RoomDetail(
      bookRoomMapId: json['bookRoomMapId'] ?? 0,
      roomTypeId: json['roomTypeId'] ?? 0,
      roomTypeName: json['roomTypeName'] ?? '',
      roomId: json['roomId'] ?? 0,
      checkInDate: DateTime.parse(
        json['checkInDate'] ?? DateTime.now().toString(),
      ),
      checkOutDate: DateTime.parse(
        json['checkOutDate'] ?? DateTime.now().toString(),
      ),
      bookingStatusId: json['bookingStatusId'] ?? 0,
      bookingStatus: json['bookingStatus'] ?? '',
      roomNo: json['roomNo'] ?? '',
      noOfAdult: json['noOfAdult'] ?? 0,
      noOfChild: json['noOfChild'] ?? 0,
      basePrice: (json['basePrice'] as num?)?.toDouble() ?? 0.0,
      discountPercentage:
          (json['discountPercentage'] as num?)?.toDouble() ?? 0.0,
      discountPrice: (json['discountPrice'] as num?)?.toDouble() ?? 0.0,
      isAdditionalDiscountPercentage:
          json['isAdditionalDiscountPercentage'] ?? false,
      additionalDiscountValue:
          (json['additionalDiscountValue'] as num?)?.toDouble() ?? 0.0,
      totalPrice: (json['totalPrice'] as num?)?.toDouble() ?? 0.0,
      grandTotal: (json['grandTotal'] as num?)?.toDouble() ?? 0.0,
      taxes:
          (json['taxes'] as List<dynamic>?)
              ?.map((tax) => TaxDetail.fromJson(tax))
              .toList() ??
          [],
      addOnDetails: json['addOnDetails'] as List<dynamic>? ?? [],
      packageDetails: json['packageDetails'] as List<dynamic>? ?? [],
      serviceDetails: json['serviceDetails'] as List<dynamic>? ?? [],
      roomTypeImages: json['roomTypeImages'] as List<dynamic>? ?? [],
      orderDetails: json['orderDetails'] as List<dynamic>? ?? [],
    );
  }
}

class CustomerDetail {
  final int guestDetailId;
  final int customerId;
  final String customerName;
  final String? name;
  final String email;
  final String? gender;
  final String mobile;
  final DateTime? dateOfBirth;
  final String? country;
  final String? state;
  final String? city;
  final String address;
  final String? specialRequest;
  final String? guestSignature;
  final bool primaryGuest;
  final List<dynamic> documents;

  CustomerDetail({
    required this.guestDetailId,
    required this.customerId,
    required this.customerName,
    this.name,
    required this.email,
    this.gender,
    required this.mobile,
    this.dateOfBirth,
    this.country,
    this.state,
    this.city,
    required this.address,
    this.specialRequest,
    this.guestSignature,
    required this.primaryGuest,
    required this.documents,
  });

  factory CustomerDetail.fromJson(Map<String, dynamic> json) {
    return CustomerDetail(
      guestDetailId: json['guestDetailId'] ?? 0,
      customerId: json['customerId'] ?? 0,
      customerName: json['customerName'] ?? '',
      name: json['name'],
      email: json['email'] ?? '',
      gender: json['gender'],
      mobile: json['mobile']?.toString() ?? '',
      dateOfBirth: json['dateOfBirth'] != null
          ? DateTime.tryParse(json['dateOfBirth'])
          : null,
      country: json['country'],
      state: json['state'],
      city: json['city'],
      address: json['address'] ?? '',
      specialRequest: json['specialRequest'],
      guestSignature: json['guestSignature'],
      primaryGuest: json['primaryGuest'] ?? false,
      documents: json['documents'] as List<dynamic>? ?? [],
    );
  }
}

class PaymentDetail {
  final int paymentId;
  final int referenceId;
  final String? referenceType;
  final double paidamount;
  final String paymentType;
  final DateTime paymentDate;

  PaymentDetail({
    required this.paymentId,
    required this.referenceId,
    this.referenceType,
    required this.paidamount,
    required this.paymentType,
    required this.paymentDate,
  });

  factory PaymentDetail.fromJson(Map<String, dynamic> json) {
    return PaymentDetail(
      paymentId: json['paymentId'] ?? 0,
      referenceId: json['referenceId'] ?? 0,
      referenceType: json['referenceType'],
      paidamount: (json['paidamount'] as num?)?.toDouble() ?? 0.0,
      paymentType: json['paymentType'] ?? '',
      paymentDate: DateTime.parse(
        json['paymentDate'] ?? DateTime.now().toString(),
      ),
    );
  }
}

class TaxDetail {
  final int taxId;
  final String taxName;
  final double taxPercentage;
  final double taxAmount;

  TaxDetail({
    required this.taxId,
    required this.taxName,
    required this.taxPercentage,
    required this.taxAmount,
  });

  factory TaxDetail.fromJson(Map<String, dynamic> json) {
    return TaxDetail(
      taxId: json['taxId'] ?? 0,
      taxName: json['taxName'] ?? '',
      taxPercentage: (json['taxPercentage'] as num?)?.toDouble() ?? 0.0,
      taxAmount: (json['taxAmount'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class Pagination {
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  Pagination({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) {
    return Pagination(
      total: json['total'] ?? 0,
      page: json['page'] ?? 0,
      limit: json['limit'] ?? 0,
      totalPages: json['totalPages'] ?? 0,
    );
  }
}
