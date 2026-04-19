import '../../core/utils/constant.dart';
import '../../views/addreservation/add_reservation_screen.dart';

class RoomTypeResponse {
  final String message;
  final List<ApiRoomType> roomTypes;

  RoomTypeResponse({required this.message, required this.roomTypes});

  factory RoomTypeResponse.fromJson(Map<String, dynamic> json) {
    return RoomTypeResponse(
      message: json['message'] ?? '',
      roomTypes:
          (json['roomType'] as List<dynamic>?)
              ?.map((item) => ApiRoomType.fromJson(item))
              .toList() ??
          [],
    );
  }
}

class ApiRoomType {
  final int roomTypeId;
  final String roomTypeName;
  final String? description;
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
  final List<RoomTypeImage> images;
  final List<RoomTypeTax> taxes;
  final List<RoomTypeAmenity> roomTypeAmenity;
  final List<RoomTypeAddon> addon;

  ApiRoomType({
    required this.roomTypeId,
    required this.roomTypeName,
    this.description,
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
    required this.images,
    required this.taxes,
    required this.roomTypeAmenity,
    required this.addon,
  });
  double get totalTaxPercentage {
    return taxes.fold(0.0, (sum, tax) => sum + tax.taxPercentage);
  }

  // Calculate total tax amount from base price
  double get calculatedTaxAmount {
    return basePrice * totalTaxPercentage / 100;
  }

  factory ApiRoomType.fromJson(Map<String, dynamic> json) {
    return ApiRoomType(
      roomTypeId: json['roomTypeId'] ?? 0,
      roomTypeName: json['roomTypeName'] ?? '',
      description: json['description'],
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

  // Convert to UI model
  RoomType toUIRoomType() {
    return RoomType(
      id: roomTypeId.toString(),
      title: roomTypeName,
      subtitle:
          description ??
          'Accommodates $adultCount adults, $childCount children',
      imageAsset: images.isNotEmpty
          ? '${BaseUrl.imageUrl}/${images.first.imagePath}'
          : 'https://t4.ftcdn.net/jpg/00/89/55/15/360_F_89551596_LdHAZRwz3i4EM4J0NHNHy2hEUYDfXc0j.jpg',
      apiRoomType:
          this, // This line is correct, the error is in the RoomType class definition.
    );
  }
}

class RoomTypeImage {
  final int imageId;
  final String imagePath;

  RoomTypeImage({required this.imageId, required this.imagePath});

  factory RoomTypeImage.fromJson(Map<String, dynamic> json) {
    return RoomTypeImage(
      imageId: json['imageId'] ?? 0,
      imagePath: json['imagePath'] ?? '',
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
  final List<RoomTypeTax> tax;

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
      tax:
          (json['tax'] as List<dynamic>?)
              ?.map((item) => RoomTypeTax.fromJson(item))
              .toList() ??
          [],
    );
  }
}
