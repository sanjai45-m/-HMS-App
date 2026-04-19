// payroll/room/create_room_response_model.dart

class CreateRoomResponse {
  final String message;

  CreateRoomResponse({required this.message});

  factory CreateRoomResponse.fromJson(Map<String, dynamic> json) {
    return CreateRoomResponse(message: json["message"] ?? "");
  }
}
