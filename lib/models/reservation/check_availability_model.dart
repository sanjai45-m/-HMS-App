class CheckAvailabilityModel {
  final String checkInDate;
  final String checkOutDate;
  final List<CheckAvailabilityRoomDetail> roomDetails;

  CheckAvailabilityModel({
    required this.checkInDate,
    required this.checkOutDate,
    required this.roomDetails,
  });

  Map<String, dynamic> toJson() {
    return {
      "checkInDate": checkInDate,
      "checkOutDate": checkOutDate,
      "roomDetails": roomDetails.map((e) => e.toJson()).toList(),
    };
  }
}

class CheckAvailabilityRoomDetail {
  final int roomId;
  final int noOfRooms;
  final int noOfAdults;
  final int noOfChildren;

  CheckAvailabilityRoomDetail({
    required this.roomId,
    required this.noOfRooms,
    required this.noOfAdults,
    required this.noOfChildren,
  });

  Map<String, dynamic> toJson() {
    return {
      "roomId": roomId,
      "noOfRooms": noOfRooms,
      "noOfAdults": noOfAdults,
      "noOfChildren": noOfChildren,
    };
  }
}
