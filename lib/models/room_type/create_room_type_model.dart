import 'dart:io';

class CreateRoomTypeModel {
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
  final List<File>? images;

  CreateRoomTypeModel({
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
    this.images,
  });

  Map<String, dynamic> toJson() {
    return {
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
    };
  }

  String formatTaxJson(List<int> taxIds) {
    return taxIds.isNotEmpty ? '[${taxIds.join(',')}]' : '[]';
  }

  String formatIds(List<int> ids) {
    return ids.isNotEmpty ? ids.join(',') : '';
  }
}
