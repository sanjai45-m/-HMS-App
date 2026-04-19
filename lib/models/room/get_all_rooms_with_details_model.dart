// payroll/room/get_all_rooms_with_details_model.dart

class GetAllRoomsWithDetailsModel {
  final int roomId;
  final String roomNumber;
  final String roomDescription;
  final String qrCodeFrorRoom;
  final bool roomStatus;
  final String createdDate;
  final String? updatedDate;
  final RoomTypeDetails roomTypeDetails;
  final BranchDetails branchDetails;

  GetAllRoomsWithDetailsModel({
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

  factory GetAllRoomsWithDetailsModel.fromJson(Map<String, dynamic> json) {
    return GetAllRoomsWithDetailsModel(
      roomId: json['roomId'],
      roomNumber: json['roomNumber'],
      roomDescription: json['roomDescription'],
      qrCodeFrorRoom: json['qrCodeFrorRoom'],
      roomStatus: json['roomStatus'],
      createdDate: json['createdDate'],
      updatedDate: json['updatedDate'],
      roomTypeDetails: RoomTypeDetails.fromJson(json['roomTypeDetails']),
      branchDetails: BranchDetails.fromJson(json['branchDetails']),
    );
  }
}

class RoomTypeDetails {
  final int roomTypeId;
  final String roomTypeName;
  final String? description;
  final int adultCount;
  final int childCount;
  final double basePrice;
  final int branchId;
  final String squareFeet;
  final bool status;
  final int roomStausId;
  final String roomStaus;
  final double totalAmount;
  final List<dynamic> images;
  final List<dynamic> roomTypeAmenity;
  final List<dynamic> taxes;

  RoomTypeDetails({
    required this.roomTypeId,
    required this.roomTypeName,
    this.description,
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

  factory RoomTypeDetails.fromJson(Map<String, dynamic> json) {
    return RoomTypeDetails(
      roomTypeId: json['roomTypeId'],
      roomTypeName: json['roomTypeName'],
      description: json['description'],
      adultCount: json['adultCount'],
      childCount: json['childCount'],
      basePrice: (json['basePrice'] as num).toDouble(),
      branchId: json['branchId'],
      squareFeet: json['squareFeet'],
      status: json['status'],
      roomStausId: json['roomStausId'],
      roomStaus: json['roomStaus'],
      totalAmount: (json['totalAmount'] as num).toDouble(),
      images: json['images'] ?? [],
      roomTypeAmenity: json['roomTypeAmenity'] ?? [],
      taxes: json['taxes'] ?? [],
    );
  }
}

class BranchDetails {
  final int branchId;
  final String branchName;
  final String branchCode;
  final String? description;
  final double starRating;
  final String? hotelImageUrl;
  final bool isActive;

  BranchDetails({
    required this.branchId,
    required this.branchName,
    required this.branchCode,
    this.description,
    required this.starRating,
    this.hotelImageUrl,
    required this.isActive,
  });

  factory BranchDetails.fromJson(Map<String, dynamic> json) {
    return BranchDetails(
      branchId: json['branchId'],
      branchName: json['branchName'],
      branchCode: json['branchCode'],
      description: json['description'],
      starRating: (json['starRating'] as num).toDouble(),
      hotelImageUrl: json['hotelImageUrl'],
      isActive: json['isActive'],
    );
  }
}
