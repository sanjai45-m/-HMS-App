class RoomTypeAvailabilityModel {
  final int roomTypeId;
  final int branchId;
  final String branchName;
  final String roomTypeName;
  final int totalRooms;
  final int cleanRooms;
  final int dirtyRooms;
  final int maintenanceRooms;
  final int totalAvailableRooms;
  final List<AvailabilityModified> availabilityModified;

  RoomTypeAvailabilityModel({
    required this.roomTypeId,
    required this.branchId,
    required this.branchName,
    required this.roomTypeName,
    required this.totalRooms,
    required this.cleanRooms,
    required this.dirtyRooms,
    required this.maintenanceRooms,
    required this.totalAvailableRooms,
    required this.availabilityModified,
  });

  factory RoomTypeAvailabilityModel.fromJson(Map<String, dynamic> json) {
    return RoomTypeAvailabilityModel(
      roomTypeId: json['roomTypeId'] ?? 0,
      branchId: json['branchId'] ?? 0,
      branchName: json['branchName'] ?? '',
      roomTypeName: json['roomTypeName'] ?? '',
      totalRooms: json['totalRooms'] ?? 0,
      cleanRooms: json['cleanRooms'] ?? 0,
      dirtyRooms: json['dirtyRooms'] ?? 0,
      maintenanceRooms: json['maintenanceRooms'] ?? 0,
      totalAvailableRooms: json['totalAvailableRooms'] ?? 0,
      availabilityModified: (json['availabilityModified'] as List<dynamic>?)
          ?.map((e) => AvailabilityModified.fromJson(e))
          .toList() ??
          [],
    );
  }
}


class AvailabilityModified {
  final int roomTypeId;
  final String date;
  final int availableRooms;
  final int occupiedRooms;

  AvailabilityModified({
    required this.roomTypeId,
    required this.date,
    required this.availableRooms,
    required this.occupiedRooms,
  });

  factory AvailabilityModified.fromJson(Map<String, dynamic> json) {
    return AvailabilityModified(
      roomTypeId: json['roomTypeId'] ?? 0,
      date: json['date'] ?? '',
      availableRooms: json['availableRooms'] ?? 0,
      occupiedRooms: json['occupiedRooms'] ?? 0,
    );
  }
}
