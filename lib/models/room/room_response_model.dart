// payroll/room/room_response_model.dart

class RoomResponse {
  final String message;
  final List<RoomModel> rooms;
  final RoomPagination pagination;

  RoomResponse({
    required this.message,
    required this.rooms,
    required this.pagination,
  });

  factory RoomResponse.fromJson(Map<String, dynamic> json) => RoomResponse(
    message: json["message"] ?? "",
    rooms: List<RoomModel>.from(
      (json["rooms"] ?? []).map((x) => RoomModel.fromJson(x)),
    ),
    pagination: RoomPagination.fromJson(json["pagination"] ?? {}),
  );
}

class RoomModel {
  final int roomId;
  final String roomNumber;
  final String roomDescription;
  final String qrCodeFrorRoom;
  final bool roomStatus;
  final String createdDate;
  final String? updatedDate;
  final RoomTypeDetails roomTypeDetails;
  final BranchDetails branchDetails;

  RoomModel({
    required this.roomId,
    required this.roomNumber,
    required this.roomDescription,
    required this.qrCodeFrorRoom,
    required this.roomStatus,
    required this.createdDate,
    this.updatedDate,
    required this.roomTypeDetails,
    required this.branchDetails,
  });

  factory RoomModel.fromJson(Map<String, dynamic> json) => RoomModel(
    roomId: json["roomId"] ?? 0,
    roomNumber: json["roomNumber"] ?? "",
    roomDescription: json["roomDescription"] ?? "",
    qrCodeFrorRoom: json["qrCodeFrorRoom"] ?? "",
    roomStatus: json["roomStatus"] ?? false,
    createdDate: json["createdDate"] ?? "",
    updatedDate: json["updatedDate"],
    roomTypeDetails: RoomTypeDetails.fromJson(json["roomTypeDetails"] ?? {}),
    branchDetails: BranchDetails.fromJson(json["branchDetails"] ?? {}),
  );

  // Helper getters for UI compatibility
  String get roomName => roomTypeDetails.roomTypeName;
  String get type => roomTypeDetails.roomTypeName;
  String get status => roomStatus ? "Active" : "Inactive";
  String get description =>
      roomDescription
      ;
}

class RoomTypeDetails {
  final int roomTypeId;
  final String roomTypeName;
  final String description;
  final int adultCount;
  final int childCount;
  final double basePrice;
  final int branchId;
  final String squareFeet;
  final bool status;
  final int roomStausId;
  final String roomStaus;
  final double totalAmount;
  final List<RoomImage> images;
  final List<dynamic> roomTypeAmenity;
  final List<dynamic> taxes;

  RoomTypeDetails({
    required this.roomTypeId,
    required this.roomTypeName,
    required this.description,
    required this.adultCount,
    required this.childCount,
    required this.basePrice,
    required this.branchId,
    required this.squareFeet,
    required this.status,
    required this.roomStausId,
    required this.roomStaus,
    required this.totalAmount,
    required this.images,
    required this.roomTypeAmenity,
    required this.taxes,
  });

  factory RoomTypeDetails.fromJson(Map<String, dynamic> json) =>
      RoomTypeDetails(
        roomTypeId: json["roomTypeId"] ?? 0,
        roomTypeName: json["roomTypeName"] ?? "",
        description: json["description"] ?? "",
        adultCount: json["adultCount"] ?? 0,
        childCount: json["childCount"] ?? 0,
        basePrice: (json["basePrice"] ?? 0.0).toDouble(),
        branchId: json["branchId"] ?? 0,
        squareFeet: json["squareFeet"] ?? "",
        status: json["status"] ?? false,
        roomStausId: json["roomStausId"] ?? 0,
        roomStaus: json["roomStaus"] ?? "",
        totalAmount: (json["totalAmount"] ?? 0.0).toDouble(),
        images: List<RoomImage>.from(
          (json["images"] ?? []).map((x) => RoomImage.fromJson(x)),
        ),
        roomTypeAmenity: json["roomTypeAmenity"] ?? [],
        taxes: json["taxes"] ?? [],
      );
}

class RoomImage {
  final int imageId;
  final String imagePath;

  RoomImage({required this.imageId, required this.imagePath});

  factory RoomImage.fromJson(Map<String, dynamic> json) => RoomImage(
    imageId: json["imageId"] ?? 0,
    imagePath: json["imagePath"] ?? "",
  );
}

class BranchDetails {
  final int branchId;
  final String branchName;
  final String branchCode;
  final String description;
  final double starRating;
  final String? hotelImageUrl;
  final bool isActive;

  BranchDetails({
    required this.branchId,
    required this.branchName,
    required this.branchCode,
    required this.description,
    required this.starRating,
    this.hotelImageUrl,
    required this.isActive,
  });

  factory BranchDetails.fromJson(Map<String, dynamic> json) => BranchDetails(
    branchId: json["branchId"] ?? 0,
    branchName: json["branchName"] ?? "",
    branchCode: json["branchCode"] ?? "",
    description: json["description"] ?? "",
    starRating: (json["starRating"] ?? 0.0).toDouble(),
    hotelImageUrl: json["hotelImageUrl"],
    isActive: json["isActive"] ?? false,
  );
}

class RoomPagination {
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  RoomPagination({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory RoomPagination.fromJson(Map<String, dynamic> json) => RoomPagination(
    total: json["total"] ?? 0,
    page: json["page"] ?? 0,
    limit: json["limit"] ?? 0,
    totalPages: json["totalPages"] ?? 0,
  );
}
