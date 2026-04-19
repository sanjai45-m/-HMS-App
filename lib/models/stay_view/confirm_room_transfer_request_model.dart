class RoomTransferRequestModel {
  final String action;
  final List<RoomTransferDetails> roomActionDetails;

  RoomTransferRequestModel({
    required this.action,
    required this.roomActionDetails,
  });

  Map<String, dynamic> toJson() {
    return {
      "action": action,
      "roomActionDetails": roomActionDetails.map((d) => d.toJson()).toList(),
    };
  }
}

class RoomTransferDetails {
  final int bookRoomMapId;
  final int roomTypeId;
  final int roomId;
  final String roomNo;
  final String checkOutDate;
  final String description;
  final double basePrice;
  final List<RoomTransferTax> roomTaxDetails;
  final double additionalPrice;
  final int? reportedBy;

  RoomTransferDetails({
    required this.bookRoomMapId,
    required this.roomTypeId,
    required this.roomId,
    required this.roomNo,
    required this.checkOutDate,
    required this.additionalPrice,
    required this.description,
    required this.basePrice,
    required this.roomTaxDetails,
    this.reportedBy,
  });

  Map<String, dynamic> toJson() {
    return {
      "bookRoomMapId": bookRoomMapId,
      "roomTypeId": roomTypeId,
      "roomId": roomId,
      "roomNo": roomNo,
      "checkOutDate": checkOutDate,
      "description": description,
      "basePrice": basePrice,
      "roomTaxDetails": roomTaxDetails.map((e) => e.toJson()).toList(),
      "additionalPrice": additionalPrice,
      "reportedBy": reportedBy,
    };
  }
}

class RoomTransferTax {
  final int taxId;
  final String taxName;
  final double taxPercentage;
  final double taxAmount;

  RoomTransferTax({
    required this.taxId,
    required this.taxName,
    required this.taxPercentage,
    required this.taxAmount,
  });

  Map<String, dynamic> toJson() {
    return {
      "taxId": taxId,
      "taxName": taxName,
      "taxPercentage": taxPercentage,
      "taxAmount": taxAmount,
    };
  }
}
