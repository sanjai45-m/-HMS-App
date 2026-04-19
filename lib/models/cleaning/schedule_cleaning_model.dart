// payroll/cleaning/schedule_cleaning_model.dart
class ScheduleCleaningRequest {
  final int roomId;
  final int cleaningStatusId;
  final DateTime scheduleDate;
  final String specialInstructions;
  final int reportedBy;
  final bool isMaintance;

  ScheduleCleaningRequest({
    required this.roomId,
    required this.cleaningStatusId,
    required this.scheduleDate,
    required this.specialInstructions,
    required this.reportedBy,
    this.isMaintance = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'roomId': roomId,
      'cleanigStatusId': cleaningStatusId,
      'scheduleDate': scheduleDate.toIso8601String(),
      'specialInstructions': specialInstructions,
      'reportedBy': reportedBy,
      'isMaintance': isMaintance,
    };
  }
}

class ScheduleCleaningResponse {
  final String message;
  final bool success;

  ScheduleCleaningResponse({required this.message, required this.success});

  factory ScheduleCleaningResponse.fromJson(Map<String, dynamic> json) {
    // If the response only contains 'message', consider it successful
    // since the API returned 200 status code with a success message
    final hasMessage = json['message'] != null;
    final isSuccessMessage =
        hasMessage &&
        (json['message'] as String).toLowerCase().contains('success');

    return ScheduleCleaningResponse(
      message: json['message'] ?? '',
      success: hasMessage && isSuccessMessage,
    );
  }
}
