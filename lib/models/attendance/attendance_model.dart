import '../../views/salary_staff/staff_attentance_ui.dart';

class AttendanceResponse {
  final List<EmployeeAttendance> employeesAttendances;
  final int presentCount;
  final int absentCount;
  final int halfDayCount;
  final int paidLeaveCount;

  AttendanceResponse({
    required this.employeesAttendances,
    required this.presentCount,
    required this.absentCount,
    required this.halfDayCount,
    required this.paidLeaveCount,
  });

  factory AttendanceResponse.fromJson(Map<String, dynamic> json) {
    return AttendanceResponse(
      employeesAttendances: (json['employeesAttendances'] as List)
          .map((e) => EmployeeAttendance.fromJson(e))
          .toList(),
      presentCount: json['presentCount'] ?? 0,
      absentCount: json['absentCount'] ?? 0,
      halfDayCount: json['halfDayCount'] ?? 0,
      paidLeaveCount: json['paidLeaveCount'] ?? 0,
    );
  }
}

class EmployeeAttendance {
  final int? attendanceId;
  final int employeeId;
  final String employeeName;
  final String employeeDept;
  final String date;
  final int? lookUpId;
  final String lookUpName;
  final int createdBy;
  final int? updatedBy;

  EmployeeAttendance({
    this.attendanceId,
    required this.employeeId,
    required this.employeeName,
    required this.employeeDept,
    required this.date,
    this.lookUpId,
    required this.lookUpName,
    required this.createdBy,
    this.updatedBy,
  });

  factory EmployeeAttendance.fromJson(Map<String, dynamic> json) {
    return EmployeeAttendance(
      attendanceId: json['attendanceId'],
      employeeId: json['employeeId'],
      employeeName: json['employeeNmae'] ?? '',
      employeeDept: json['employeeDept'] ?? '',
      date: json['date'] ?? '',
      lookUpId: json['lookUpId'],
      lookUpName: json['lookUpNmae'] ?? '',
      createdBy: json['createdBy'] ?? 0,
      updatedBy: json['updatedBy'],
    );
  }

  // Convert to your existing Employee model
  Employee toEmployee() {
    return Employee(
      employeeId: employeeId,
      name: employeeName,
      department: employeeDept,
      buttons: const ['P', 'A'], // or whatever buttons you need
      currentStatus: lookUpName,
      lookUpId: lookUpId, // Make sure this is not null when attendance exists
    );
  }

  List<String> _getAttendanceButtons(String lookUpName) {
    switch (lookUpName.toLowerCase()) {
      case 'present':
        return ['P', 'A'];
      case 'absent':
        return ['A', 'P'];
      case 'half day':
        return ['H', 'A'];
      case 'paid leave':
        return ['L', 'A'];
      default:
        return ['P', 'A'];
    }
  }
}
