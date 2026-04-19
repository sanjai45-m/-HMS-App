import 'dart:ui';

class HousekeepingResponse {
  final String message;
  final List<HousekeepingData> data;

  HousekeepingResponse({required this.message, required this.data});

  factory HousekeepingResponse.fromJson(Map<String, dynamic> json) {
    return HousekeepingResponse(
      message: json['message'] ?? '',
      data: (json['data'] as List<dynamic>?)?.map((item) => HousekeepingData.fromJson(item)).toList() ?? [],
    );
  }
}

class HousekeepingData {
  final int houseKeepingAndMaintanceId;
  final int roomId;
  final String roomNumber;
  final String roomTypeName;
  final int cleaningStatusId;
  final String cleaningStatus;
  final DateTime scheduleDate;
  final DateTime lastCleanedDate;
  final String specialInstructions;
  final String reportedBy;
  final bool isMaintance;
  final String lastReportedBy;
  final String workDoneBy;
  final int? workDoneById;

  HousekeepingData({
    required this.houseKeepingAndMaintanceId,
    required this.roomId,
    required this.roomNumber,
    required this.roomTypeName,
    required this.cleaningStatusId,
    required this.cleaningStatus,
    required this.scheduleDate,
    required this.lastCleanedDate,
    required this.specialInstructions,
    required this.reportedBy,
    required this.isMaintance,
    required this.lastReportedBy,
    required this.workDoneBy,
    this.workDoneById,
  });

  factory HousekeepingData.fromJson(Map<String, dynamic> json) {
    return HousekeepingData(
      houseKeepingAndMaintanceId: json['houseKeepingAndMaintanceId'] ?? 0,
      roomId: json['roomId'] ?? 0,
      roomNumber: json['roomNumber'] ?? '',
      roomTypeName: json['roomTypeName'] ?? '',
      cleaningStatusId: json['cleaningStatusId'] ?? 0,
      cleaningStatus: json['cleaningStatus'] ?? '',
      scheduleDate: DateTime.parse(
        json['scheduleDate'] ?? DateTime.now().toString(),
      ),
      lastCleanedDate: DateTime.parse(
        json['lastCleanedDate'] ?? DateTime.now().toString(),
      ),
      specialInstructions: json['specialInstructions'] ?? '',
      reportedBy: json['reportedBy'] ?? '',
      isMaintance: json['isMaintance'] ?? false,
      lastReportedBy: json['lastReportedBy'] ?? '',
      workDoneBy: json['workDoneBy'] ?? '',
      workDoneById: json['workDoneById'] ?? 0,
    );
  }

  Color get statusColor {
    switch (cleaningStatus.toLowerCase()) {
      case 'maintenance':
        return const Color(0xFF2F80ED); // Blue
      case 'dirty':
        return const Color(0xFFE13535); // Red
      case 'clean':
        return const Color(0xFF1FA155); // Green
      default:
        return const Color(0xFF2F80ED);
    }
  }

  // Helper method to get icon based on cleaning status
  String get statusIcon {
    switch (cleaningStatus.toLowerCase()) {
      case 'maintenance':
        return 'assets/images/room_blue.png';
      case 'dirty':
        return 'assets/images/room_red.png';
      case 'clean ':
        return 'assets/images/room_green.png';
      default:
        return 'assets/images/room_blue.png';
    }
  }

  // Helper method to format date for display
  String get formattedDate {
    return '${scheduleDate.day} ${_getMonthName(scheduleDate.month)} ${scheduleDate.year}, ${_formatTime(scheduleDate)}';
  }

  String _getMonthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month - 1];
  }

  String _formatTime(DateTime date) {
    final hour = date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour < 12 ? 'AM' : 'PM';
    return '${hour == 0 ? 12 : hour}:$minute $period';
  }
}
