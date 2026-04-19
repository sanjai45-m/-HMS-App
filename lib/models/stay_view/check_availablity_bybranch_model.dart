class CheckAvailabilityByBranchResponseModel {
  final bool isAvailable;
  final List<AvailableByBranchRoomType> availableCount;
  final int availableCountInNumber;

  CheckAvailabilityByBranchResponseModel({
    required this.isAvailable,
    required this.availableCount,
    required this.availableCountInNumber,
  });

  factory CheckAvailabilityByBranchResponseModel.fromJson(Map<String, dynamic> json) {
    return CheckAvailabilityByBranchResponseModel(
      isAvailable: json['isAvailable'] ?? false,
      availableCount: (json['availableCount'] as List)
          .map((item) => AvailableByBranchRoomType.fromJson(item))
          .toList(),
      availableCountInNumber: json['availableCountInNumber'] ?? 0,
    );
  }
}

class AvailableByBranchRoomType {
  final int roomTypeId;
  final String roomTypeName;
  final String? description;
  final int adultCount;
  final int childCount;
  final double basePrice;
  final List<AvailableByBranchDiscountDetails> discountDetails;
  final double taxAmount;
  final int branchId;
  final String branchName;
  final String? squareFeet;
  final bool status;
  final double totalAmount;
  final int totalAvailableRooms;
  final List<AvailableByBranchRoomDetail> roomDetails;
  final List<AvailableByBranchImageModel> images;
  final List<AvailableByBranchTaxDetail> taxDetails;
  final List<AvailableByBranchAmenityModel> roomTypeAmenity;
  final List<AvailableByBranchAddOnModel> addon;

  AvailableByBranchRoomType({
    required this.roomTypeId,
    required this.roomTypeName,
    this.description,
    required this.adultCount,
    required this.childCount,
    required this.basePrice,
    required this.discountDetails,
    required this.taxAmount,
    required this.branchId,
    required this.branchName,
    this.squareFeet,
    required this.status,
    required this.totalAmount,
    required this.totalAvailableRooms,
    required this.roomDetails,
    required this.images,
    required this.taxDetails,
    required this.roomTypeAmenity,
    required this.addon,
  });

  factory AvailableByBranchRoomType.fromJson(Map<String, dynamic> json) {
    return AvailableByBranchRoomType(
      roomTypeId: json['roomTypeId'],
      roomTypeName: json['roomTypeName'],
      description: json['description'],
      adultCount: json['adultCount'],
      childCount: json['childCount'],
      basePrice: (json['basePrice'] as num).toDouble(),
      discountDetails: (json['discountDetails'] as List)
          .map((item) => AvailableByBranchDiscountDetails.fromJson(item))
          .toList(),
      taxAmount: (json['taxAmount'] as num).toDouble(),
      branchId: json['branchId'],
      branchName: json['branchName'],
      squareFeet: json['squareFeet'],
      status: json['status'] ?? false,
      totalAmount: (json['totalAmount'] as num).toDouble(),
      totalAvailableRooms: json['totalAvalableRooms'] ?? 0,
      roomDetails: (json['roomDetails'] as List)
          .map((item) => AvailableByBranchRoomDetail.fromJson(item))
          .toList(),
      images: (json['images'] as List)
          .map((item) => AvailableByBranchImageModel.fromJson(item))
          .toList(),
      taxDetails: (json['taxDetails'] as List)
          .map((item) => AvailableByBranchTaxDetail.fromJson(item))
          .toList(),
      roomTypeAmenity: (json['roomTypeAmenity'] as List)
          .map((item) => AvailableByBranchAmenityModel.fromJson(item))
          .toList(),
      addon: (json['addon'] as List)
          .map((item) => AvailableByBranchAddOnModel.fromJson(item))
          .toList(),
    );
  }
}

class AvailableByBranchDiscountDetails {
  final double discountPercentage;
  final double basePrice;
  final double discountAmount;
  final double discountedPrice;

  AvailableByBranchDiscountDetails({
    required this.discountPercentage,
    required this.basePrice,
    required this.discountAmount,
    required this.discountedPrice,
  });

  factory AvailableByBranchDiscountDetails.fromJson(Map<String, dynamic> json) {
    return AvailableByBranchDiscountDetails(
      discountPercentage: json['discountPercentage'],
      basePrice: json['basePrice'],
      discountAmount: json['discountAmount'],
      discountedPrice: json['discountedPrice'],
    );
  }
}

class AvailableByBranchRoomDetail {
  final int roomId;
  final String roomNo;
  final int roomStatusId;
  final String roomStatus;

  AvailableByBranchRoomDetail({
    required this.roomId,
    required this.roomNo,
    required this.roomStatusId,
    required this.roomStatus,
  });

  factory AvailableByBranchRoomDetail.fromJson(Map<String, dynamic> json) {
    return AvailableByBranchRoomDetail(
      roomId: json['roomId'],
      roomNo: json['roomNo'],
      roomStatusId: json['roomStatusId'],
      roomStatus: json['roomStatus'],
    );
  }
}

class AvailableByBranchImageModel {
  final int imageId;
  final String imagePath;

  AvailableByBranchImageModel({
    required this.imageId,
    required this.imagePath,
  });

  factory AvailableByBranchImageModel.fromJson(Map<String, dynamic> json) {
    return AvailableByBranchImageModel(
      imageId: json['imageId'],
      imagePath: json['imagePath'],
    );
  }
}

class AvailableByBranchTaxDetail {
  final int taxId;
  final String taxName;
  final double taxPercentage;
  final double amount;

  AvailableByBranchTaxDetail({
    required this.taxId,
    required this.taxName,
    required this.taxPercentage,
    required this.amount,
  });

  factory AvailableByBranchTaxDetail.fromJson(Map<String, dynamic> json) {
    return AvailableByBranchTaxDetail(
      taxId: json['taxId'],
      taxName: json['taxName'],
      taxPercentage: (json['taxPercentage'] as num).toDouble(),
      amount: (json['amount'] as num).toDouble(),
    );
  }
}

class AvailableByBranchAmenityModel {
  final int amenityId;
  final String amenityName;
  final String imagePath;
  final bool amenityStatus;

  AvailableByBranchAmenityModel({
    required this.amenityId,
    required this.amenityName,
    required this.imagePath,
    required this.amenityStatus,
  });

  factory AvailableByBranchAmenityModel.fromJson(Map<String, dynamic> json) {
    return AvailableByBranchAmenityModel(
      amenityId: json['amenityId'],
      amenityName: json['amenityName'],
      imagePath: json['imagePath'],
      amenityStatus: json['amenityStatus'],
    );
  }
}

class AvailableByBranchAddOnModel {
  final int addOnId;
  final String addOnName;
  final String description;
  final double price;
  final double addOnTaxAmount;
  final double totalPrice;
  final double roomPricewithExcludedTax;
  final double totalPriceWithRoom;
  final List<AvailableByBranchAddOnTax> tax;

  AvailableByBranchAddOnModel({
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

  factory AvailableByBranchAddOnModel.fromJson(Map<String, dynamic> json) {
    return AvailableByBranchAddOnModel(
      addOnId: json['addOnId'],
      addOnName: json['addOnName'],
      description: json['description'],
      price: (json['price'] as num).toDouble(),
      addOnTaxAmount: (json['addOnTaxAmount'] as num).toDouble(),
      totalPrice: (json['totalPrice'] as num).toDouble(),
      roomPricewithExcludedTax:
      (json['roomPricewithExcludedTax'] as num).toDouble(),
      totalPriceWithRoom: (json['totalPriceWithRoom'] as num).toDouble(),
      tax: (json['tax'] as List)
          .map((item) => AvailableByBranchAddOnTax.fromJson(item))
          .toList(),
    );
  }
}

class AvailableByBranchAddOnTax {
  final int taxId;
  final String taxName;
  final double taxPercentage;
  final double taxAmount;

  AvailableByBranchAddOnTax({
    required this.taxId,
    required this.taxName,
    required this.taxPercentage,
    required this.taxAmount,
  });

  factory AvailableByBranchAddOnTax.fromJson(Map<String, dynamic> json) {
    return AvailableByBranchAddOnTax(
      taxId: json['taxId'],
      taxName: json['taxName'],
      taxPercentage: (json['taxPercentage'] as num).toDouble(),
      taxAmount: (json['taxAmount'] as num).toDouble(),
    );
  }
}
