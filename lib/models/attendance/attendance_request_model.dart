class AttendanceRequest {
  final String date;
  final int employeeId;
  final int lookUpId;
  final int? attendanceId;
  final String? inTime;
  final String? outTime;

  AttendanceRequest({
    required this.date,
    required this.employeeId,
    required this.lookUpId,
    this.attendanceId,
    this.inTime,
    this.outTime,
  });

  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'employeeId': employeeId,
      'lookUpId': lookUpId,
      'attendanceId': attendanceId,
      'inTime': inTime,
      'outTime': outTime,
    };
  }
}

class AttendanceResponseModel {
  final String message;

  AttendanceResponseModel({required this.message});

  factory AttendanceResponseModel.fromJson(Map<String, dynamic> json) {
    return AttendanceResponseModel(message: json['message'] ?? '');
  }
}
