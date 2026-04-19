class MarkDeliveredRequest {
  final int laundryRequestId;

  MarkDeliveredRequest({required this.laundryRequestId});

  Map<String, dynamic> toJson() => {"laundryRequestId": laundryRequestId};
}

class MarkDeliveredResponse {
  final String message;

  MarkDeliveredResponse({required this.message});

  factory MarkDeliveredResponse.fromJson(Map<String, dynamic> json) =>
      MarkDeliveredResponse(message: json["message"] ?? "");
}
