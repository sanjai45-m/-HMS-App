// room_type_response_models.dart

class GetAllRoomTypeResponse {
  final String message;
  final List<RoomType> roomTypes;
  final PaginationResponse pagination;

  GetAllRoomTypeResponse({
    required this.message,
    required this.roomTypes,
    required this.pagination,
  });

  factory GetAllRoomTypeResponse.fromJson(Map<String, dynamic> json) {
    return GetAllRoomTypeResponse(
      message: json['message'] ?? '',
      roomTypes:
          (json['roomTypes'] as List<dynamic>?)
              ?.map((item) => RoomType.fromJson(item))
              .toList() ??
          [],
      pagination: PaginationResponse.fromJson(json['pagination']),
    );
  }
}

class RoomType {
  final int roomTypeId;
  final String roomTypeName;
  final String roomTypeCode;

  final String description;
  final int adultCount;
  final int childCount;
  final double basePrice;
  final double taxAmount;
  final int branchId;
  final String branchName;
  final String squareFeet;
  final bool status;
  final double totalAmount;
  final int totalRooms;
  final String createdDate;
  final String updatedDate;
  final List<RoomTypeImage> images;
  final List<RoomTypeTax> taxes;
  final List<RoomTypeAmenity> roomTypeAmenity;
  final List<RoomTypeAddon> addon;

  RoomType({
    required this.roomTypeId,
    required this.roomTypeName,
    required this.description,
    required this.adultCount,
    required this.childCount,
    required this.basePrice,
    required this.taxAmount,
    required this.branchId,
    required this.branchName,
    required this.squareFeet,
    required this.status,
    required this.totalAmount,
    required this.totalRooms,
    required this.createdDate,
    required this.updatedDate,
    required this.images,
    required this.taxes,
    required this.roomTypeAmenity,
    required this.addon,
    required this.roomTypeCode,
  });

  factory RoomType.fromJson(Map<String, dynamic> json) {
    return RoomType(
      roomTypeId: json['roomTypeId'] ?? 0,
      roomTypeName: json['roomTypeName'] ?? '',
      roomTypeCode: json['roomTypeCode'] ?? '',
      description: json['description'] ?? '',
      adultCount: json['adultCount'] ?? 0,
      childCount: json['childCount'] ?? 0,
      basePrice: (json['basePrice'] as num?)?.toDouble() ?? 0.0,
      taxAmount: (json['taxAmount'] as num?)?.toDouble() ?? 0.0,
      branchId: json['branchId'] ?? 0,
      branchName: json['branchName'] ?? '',
      squareFeet: json['squareFeet'] ?? '',
      status: json['status'] ?? false,
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
      totalRooms: json['totalRooms'] ?? 0,
      createdDate: json['createdDate'] ?? '',
      updatedDate: json['updatedDate'] ?? '',
      images:
          (json['images'] as List<dynamic>?)
              ?.map((item) => RoomTypeImage.fromJson(item))
              .toList() ??
          [],
      taxes:
          (json['taxes'] as List<dynamic>?)
              ?.map((item) => RoomTypeTax.fromJson(item))
              .toList() ??
          [],
      roomTypeAmenity:
          (json['roomTypeAmenity'] as List<dynamic>?)
              ?.map((item) => RoomTypeAmenity.fromJson(item))
              .toList() ??
          [],
      addon:
          (json['addon'] as List<dynamic>?)
              ?.map((item) => RoomTypeAddon.fromJson(item))
              .toList() ??
          [],
    );
  }
}

class RoomTypeImage {
  final String imagePath;
  final int imageId;
  final bool isPrimary;

  RoomTypeImage({required this.imagePath, required this.isPrimary, required this.imageId});

  factory RoomTypeImage.fromJson(Map<String, dynamic> json) {
    return RoomTypeImage(
      imagePath: json['imagePath'] ?? '',
      isPrimary: json['isPrimary'] ?? false,
      imageId: json['imageId'] ?? '',

    );
  }
}

class RoomTypeTax {
  final int taxId;
  final String taxName;
  final double taxPercentage;
  final double taxAmount;

  RoomTypeTax({
    required this.taxId,
    required this.taxName,
    required this.taxPercentage,
    required this.taxAmount,
  });

  factory RoomTypeTax.fromJson(Map<String, dynamic> json) {
    return RoomTypeTax(
      taxId: json['taxId'] ?? 0,
      taxName: json['taxName'] ?? '',
      taxPercentage: (json['taxPercentage'] as num?)?.toDouble() ?? 0.0,
      taxAmount: (json['taxAmount'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class RoomTypeAmenity {
  final int amenityId;
  final String amenityName;
  final String imagePath;
  final bool amenityStatus;

  RoomTypeAmenity({
    required this.amenityId,
    required this.amenityName,
    required this.imagePath,
    required this.amenityStatus,
  });

  factory RoomTypeAmenity.fromJson(Map<String, dynamic> json) {
    return RoomTypeAmenity(
      amenityId: json['amenityId'] ?? 0,
      amenityName: json['amenityName'] ?? '',
      imagePath: json['imagePath'] ?? '',
      amenityStatus: json['amenityStatus'] ?? false,
    );
  }
}

class RoomTypeAddon {
  final int addOnId;
  final String addOnName;
  final String description;
  final double price;
  final double addOnTaxAmount;
  final double totalPrice;
  final double roomPricewithExcludedTax;
  final double totalPriceWithRoom;
  final List<dynamic> tax;

  RoomTypeAddon({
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

  factory RoomTypeAddon.fromJson(Map<String, dynamic> json) {
    return RoomTypeAddon(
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
      tax: json['tax'] as List<dynamic>? ?? [],
    );
  }
}

class PaginationResponse {
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  PaginationResponse({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory PaginationResponse.fromJson(Map<String, dynamic> json) {
    return PaginationResponse(
      total: json['total'] ?? 0,
      page: json['page'] ?? 0,
      limit: json['limit'] ?? 0,
      totalPages: json['totalPages'] ?? 0,
    );
  }
}
