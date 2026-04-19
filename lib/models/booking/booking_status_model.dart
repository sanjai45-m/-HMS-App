// payroll/booking_status_model.dart
class BookingStatus {
  final int bookingStatusId;
  final String statusName;
  final bool status;

  BookingStatus({
    required this.bookingStatusId,
    required this.statusName,
    required this.status,
  });

  factory BookingStatus.fromJson(Map<String, dynamic> json) {
    return BookingStatus(
      bookingStatusId: json['bookingStatusId'] ?? 0,
      statusName: json['statusName'] ?? '',
      status: json['status'] ?? false,
    );
  }
}

class BookingStatusResponse {
  final String message;
  final List<BookingStatus> bookingStatuses;

  BookingStatusResponse({required this.message, required this.bookingStatuses});

  factory BookingStatusResponse.fromJson(Map<String, dynamic> json) {
    return BookingStatusResponse(
      message: json['message'] ?? '',
      bookingStatuses: (json['bookingStatuses'] as List? ?? [])
          .map((status) => BookingStatus.fromJson(status))
          .toList(),
    );
  }
}

class UpdateBookingStatusRequest {
  final List<int> bookingRoomMapIds;
  final int bookingStatusId;

  UpdateBookingStatusRequest({
    required this.bookingRoomMapIds,
    required this.bookingStatusId,
  });

  Map<String, dynamic> toJson() {
    return {'bookingRoomMapIds': bookingRoomMapIds, 'bookingStatusId': bookingStatusId};
  }
}

class UpdateBookingStatusResponse {
  final String message;
  final bool success;

  UpdateBookingStatusResponse({required this.message, required this.success});

  factory UpdateBookingStatusResponse.fromJson(Map<String, dynamic> json) {
    return UpdateBookingStatusResponse(
      message: json['message'] ?? '',
      success: json['success'] ?? false,
    );
  }
}
