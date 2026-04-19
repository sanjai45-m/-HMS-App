// payroll/room/create_room_request_model.dart

class CreateRoomRequest {
  final int branchId;
  final int roomTypeId;
  final List<RoomDetail> rooms;

  CreateRoomRequest({
    required this.branchId,
    required this.roomTypeId,
    required this.rooms,
  });

  Map<String, dynamic> toJson() => {
    "branchId": branchId,
    "roomTypeId": roomTypeId,
    "rooms": rooms.map((room) => room.toJson()).toList(),
  };
}

class RoomDetail {
  final String roomNumber;
  final String description;
  final bool status;

  RoomDetail({
    required this.roomNumber,
    required this.description,
    required this.status,
  });

  Map<String, dynamic> toJson() => {
    "roomNumber": roomNumber,
    "description": description,
    "status": status,
  };
}