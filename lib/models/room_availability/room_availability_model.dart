class RoomAvailabilityResponse {
  final String message;
  final bool isAvailable;
  final int availableCountInNumber;
  final List<AvailableRoomType> availableCount;

  RoomAvailabilityResponse({
    required this.message,
    required this.isAvailable,
    required this.availableCountInNumber,
    required this.availableCount,
  });

  factory RoomAvailabilityResponse.fromJson(Map<String, dynamic> json) {
    return RoomAvailabilityResponse(
      message: json['message'] ?? '',
      isAvailable: json['isAvailable'] ?? false,
      availableCountInNumber: json['availableCountInNumber'] ?? 0,
      availableCount:
          (json['availableCount'] as List<dynamic>?)
              ?.map((item) => AvailableRoomType.fromJson(item))
              .toList() ??
          [],
    );
  }
}

class AvailableRoomType {
  final int roomTypeId;
  final String roomTypeName;
  final String description;
  final int adultCount;
  final int childCount;
  final double basePrice;
  final List<DiscountDetail> discountDetails;
  final double taxAmount;
  final int branchId;
  final String branchName;
  final String squareFeet;
  final bool status;
  final double totalAmount;
  final int totalAvalableRooms;
  final List<RoomDetail> roomDetails;
  final List<RoomImage> images;
  final List<TaxDetail> taxDetails;
  final List<RoomAmenity> roomTypeAmenity;
  final List<Addon> addon;

  AvailableRoomType({
    required this.roomTypeId,
    required this.roomTypeName,
    required this.description,
    required this.adultCount,
    required this.childCount,
    required this.basePrice,
    required this.discountDetails,
    required this.taxAmount,
    required this.branchId,
    required this.branchName,
    required this.squareFeet,
    required this.status,
    required this.totalAmount,
    required this.totalAvalableRooms,
    required this.roomDetails,
    required this.images,
    required this.taxDetails,
    required this.roomTypeAmenity,
    required this.addon,
  });

  factory AvailableRoomType.fromJson(Map<String, dynamic> json) {
    return AvailableRoomType(
      roomTypeId: json['roomTypeId'] ?? 0,
      roomTypeName: json['roomTypeName'] ?? '',
      description: json['description'] ?? '',
      adultCount: json['adultCount'] ?? 0,
      childCount: json['childCount'] ?? 0,
      basePrice: (json['basePrice'] as num?)?.toDouble() ?? 0.0,
      discountDetails:
          (json['discountDetails'] as List<dynamic>?)
              ?.map((item) => DiscountDetail.fromJson(item))
              .toList() ??
          [],
      taxAmount: (json['taxAmount'] as num?)?.toDouble() ?? 0.0,
      branchId: json['branchId'] ?? 0,
      branchName: json['branchName'] ?? '',
      squareFeet: json['squareFeet'] ?? '',
      status: json['status'] ?? false,
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
      totalAvalableRooms: json['totalAvalableRooms'] ?? 0,
      roomDetails:
          (json['roomDetails'] as List<dynamic>?)
              ?.map((item) => RoomDetail.fromJson(item))
              .toList() ??
          [],
      images:
          (json['images'] as List<dynamic>?)
              ?.map((item) => RoomImage.fromJson(item))
              .toList() ??
          [],
      taxDetails:
          (json['taxDetails'] as List<dynamic>?)
              ?.map((item) => TaxDetail.fromJson(item))
              .toList() ??
          [],
      roomTypeAmenity:
          (json['roomTypeAmenity'] as List<dynamic>?)
              ?.map((item) => RoomAmenity.fromJson(item))
              .toList() ??
          [],
      addon:
          (json['addon'] as List<dynamic>?)
              ?.map((item) => Addon.fromJson(item))
              .toList() ??
          [],
    );
  }

  // Helper method to get only clean rooms
  List<RoomDetail> get cleanRooms {
    return roomDetails.where((room) => room.roomStatusId == 1).toList();
  }

  // Helper method to check if room type has available clean rooms
  bool get hasCleanRooms => cleanRooms.isNotEmpty;
}

class DiscountDetail {
  final double discountPercentage;
  final double basePrice;
  final double discountAmount;
  final double discountedPrice;

  DiscountDetail({
    required this.discountPercentage,
    required this.basePrice,
    required this.discountAmount,
    required this.discountedPrice,
  });

  factory DiscountDetail.fromJson(Map<String, dynamic> json) {
    return DiscountDetail(
      discountPercentage:
          (json['discountPercentage'] as num?)?.toDouble() ?? 0.0,
      basePrice: (json['basePrice'] as num?)?.toDouble() ?? 0.0,
      discountAmount: (json['discountAmount'] as num?)?.toDouble() ?? 0.0,
      discountedPrice: (json['discountedPrice'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class RoomDetail {
  final int roomId;
  final String roomNo;
  final int roomStatusId;
  final String roomStatus;

  RoomDetail({
    required this.roomId,
    required this.roomNo,
    required this.roomStatusId,
    required this.roomStatus,
  });

  factory RoomDetail.fromJson(Map<String, dynamic> json) {
    return RoomDetail(
      roomId: json['roomId'] ?? 0,
      roomNo: json['roomNo'] ?? '',
      roomStatusId: json['roomStatusId'] ?? 0,
      roomStatus: json['roomStatus'] ?? '',
    );
  }
}

class RoomImage {
  final int imageId;
  final String imagePath;

  RoomImage({required this.imageId, required this.imagePath});

  factory RoomImage.fromJson(Map<String, dynamic> json) {
    return RoomImage(
      imageId: json['imageId'] ?? 0,
      imagePath: json['imagePath'] ?? '',
    );
  }
}

class TaxDetail {
  final int taxId;
  final String taxName;
  final double taxPercentage;
  final double amount;

  TaxDetail({
    required this.taxId,
    required this.taxName,
    required this.taxPercentage,
    required this.amount,
  });

  factory TaxDetail.fromJson(Map<String, dynamic> json) {
    return TaxDetail(
      taxId: json['taxId'] ?? 0,
      taxName: json['taxName'] ?? '',
      taxPercentage: (json['taxPercentage'] as num?)?.toDouble() ?? 0.0,
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class RoomAmenity {
  final int amenityId;
  final String amenityName;
  final String imagePath;
  final bool amenityStatus;

  RoomAmenity({
    required this.amenityId,
    required this.amenityName,
    required this.imagePath,
    required this.amenityStatus,
  });

  factory RoomAmenity.fromJson(Map<String, dynamic> json) {
    return RoomAmenity(
      amenityId: json['amenityId'] ?? 0,
      amenityName: json['amenityName'] ?? '',
      imagePath: json['imagePath'] ?? '',
      amenityStatus: json['amenityStatus'] ?? false,
    );
  }
}

class Addon {
  final int addOnId;
  final String addOnName;
  final String description;
  final double price;
  final double addOnTaxAmount;
  final double totalPrice;
  final double roomPricewithExcludedTax;
  final double totalPriceWithRoom;
  final List<AddonTax> tax;

  Addon({
    required this.addOnId,
    required this.addOnName,
    required this.description,
    required this.price,
    required this.addOnTaxAmount,
    required this.totalPrice,
    required this.roomPricewithExcludedTax,
    required this.totalPriceWithRoom,
    required this.tax,
  });

  factory Addon.fromJson(Map<String, dynamic> json) {
    return Addon(
      addOnId: json['addOnId'] ?? 0,
      addOnName: json['addOnName'] ?? '',
      description: json['description'] ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      addOnTaxAmount: (json['addOnTaxAmount'] as num?)?.toDouble() ?? 0.0,
      totalPrice: (json['totalPrice'] as num?)?.toDouble() ?? 0.0,
      roomPricewithExcludedTax:
          (json['roomPricewithExcludedTax'] as num?)?.toDouble() ?? 0.0,
      totalPriceWithRoom:
          (json['totalPriceWithRoom'] as num?)?.toDouble() ?? 0.0,
      tax:
          (json['tax'] as List<dynamic>?)
              ?.map((item) => AddonTax.fromJson(item))
              .toList() ??
          [],
    );
  }
}

class AddonTax {
  final int taxId;
  final String taxName;
  final double taxPercentage;
  final double taxAmount;

  AddonTax({
    required this.taxId,
    required this.taxName,
    required this.taxPercentage,
    required this.taxAmount,
  });

  factory AddonTax.fromJson(Map<String, dynamic> json) {
    return AddonTax(
      taxId: json['taxId'] ?? 0,
      taxName: json['taxName'] ?? '',
      taxPercentage: (json['taxPercentage'] as num?)?.toDouble() ?? 0.0,
      taxAmount: (json['taxAmount'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
