// payroll/room/update_room_request_model.dart

class UpdateRoomRequest {
  final int roomId;
  final String roomNumber;
  final int roomTypeId;
  final String description;
  final bool status;

  UpdateRoomRequest({
    required this.roomId,
    required this.roomNumber,
    required this.roomTypeId,
    required this.description,
    required this.status,
  });

  Map<String, dynamic> toJson() => {
    "roomId": roomId,
    "roomNumber": roomNumber,
    "roomTypeId": roomTypeId,
    "description": description,
    "status": status,
  };
}

class UpdateRoomResponse {
  final String message;
  final List<dynamic>? updatedRooms; // Adjust based on actual API response

  UpdateRoomResponse({required this.message, this.updatedRooms});

  factory UpdateRoomResponse.fromJson(Map<String, dynamic> json) =>
      UpdateRoomResponse(
        message: json["message"] ?? "Room updated successfully",
        updatedRooms: json["updatedRooms"],
      );
}
