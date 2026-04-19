class HousekeepingApiResponse {
  final String message;
  final List<HousekeepingDetail> data;

  HousekeepingApiResponse({required this.message, required this.data});

  factory HousekeepingApiResponse.fromJson(Map<String, dynamic> json) {
    return HousekeepingApiResponse(
      message: json['message'] ?? '',
      data: (json['data'] as List)
          .map((item) => HousekeepingDetail.fromJson(item))
          .toList(),
    );
  }
}

class HousekeepingDetail {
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
  final int? workDoneById;
  final String workDoneBy;

  HousekeepingDetail({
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
    this.workDoneById,
    required this.workDoneBy,
  });

  factory HousekeepingDetail.fromJson(Map<String, dynamic> json) {
    return HousekeepingDetail(
      houseKeepingAndMaintanceId: json['houseKeepingAndMaintanceId'] ?? 0,
      roomId: json['roomId'] ?? 0,
      roomNumber: json['roomNumber'] ?? '',
      roomTypeName: json['roomTypeName'] ?? '',
      cleaningStatusId: json['cleaningStatusId'] ?? 0,
      cleaningStatus: json['cleaningStatus'] ?? '',
      scheduleDate: DateTime.parse(
        json['scheduleDate'] ?? DateTime.now().toIso8601String(),
      ),
      lastCleanedDate: DateTime.parse(
        json['lastCleanedDate'] ?? DateTime.now().toIso8601String(),
      ),
      specialInstructions: json['specialInstructions'] ?? '',
      reportedBy: json['reportedBy'] ?? '',
      isMaintance: json['isMaintance'] ?? false,
      lastReportedBy: json['lastReportedBy'] ?? '',
      workDoneById: json['workDoneById'],
      workDoneBy: json['workDoneBy'] ?? '',
    );
  }
}
