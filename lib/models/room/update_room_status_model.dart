// payroll/room/update_room_status_model.dart
class UpdateRoomStatusRequest {
  final List<int> roomIds;
  final int roomStatus;

  UpdateRoomStatusRequest({required this.roomIds, required this.roomStatus});

  Map<String, dynamic> toJson() => {'roomIds': roomIds, 'status': roomStatus};
}

class UpdateRoomStatusResponse {
  final String message;
  final int status;

  UpdateRoomStatusResponse({required this.message, required this.status});

  factory UpdateRoomStatusResponse.fromJson(Map<String, dynamic> json) {
    return UpdateRoomStatusResponse(
      message: json['message'] ?? '',
      status: json['status'] ?? 0,
    );
  }
}
