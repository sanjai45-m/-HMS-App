import 'dart:io';

class UpdateRoomTypeModel {
  final int RoomTypeID;
  final int branchId;
  final String roomTypeName;
  final String? description;
  final String squareFeet;
  final int adultCount;
  final int childCount;
  final double basePrice;
  final List<int> taxIds;
  final List<int> amenityIds;
  final List<int> addOnIds;
  final List<int> RoomImageIdstoDelete;
  final List<File>? images;
  final bool status;

  UpdateRoomTypeModel({
    required this.RoomTypeID,
    required this.branchId,
    required this.roomTypeName,
    this.description,
    required this.squareFeet,
    required this.adultCount,
    required this.childCount,
    required this.basePrice,
    required this.taxIds,
    required this.amenityIds,
    required this.addOnIds,
    required this.RoomImageIdstoDelete,
    required this.status,
    this.images,
  });

  Map<String, dynamic> toJson() {
    return {
      'RoomTypeID': RoomTypeID.toString(),
      'BranchId': branchId.toString(),
      'RoomTypeName': roomTypeName,
      'Description': description ?? '',
      'SquareFeet': squareFeet,
      'AdultCount': adultCount.toString(),
      'ChildCount': childCount.toString(),
      'BasePrice': basePrice.toString(),
      'TaxJson': formatTaxJson(taxIds),
      'AmenityIds': formatIds(amenityIds),
      'AddOnIds': formatIds(addOnIds),
      'RoomImageIdstoDelete': formatIds(RoomImageIdstoDelete),
      'Status': status.toString(),
    };
  }

  String formatTaxJson(List<int> taxIds) {
    return taxIds.isNotEmpty ? '[${taxIds.join(',')}]' : '[]';
  }

  String formatIds(List<int> ids) {
    return ids.isNotEmpty ? ids.join(',') : '';
  }
}
