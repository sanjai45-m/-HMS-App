class HouseKeepingModel {
  final HouseKeepingDetails houseKeepingDetails;

  HouseKeepingModel({required this.houseKeepingDetails});

  factory HouseKeepingModel.fromJson(Map<String, dynamic> json) {
    return HouseKeepingModel(
      houseKeepingDetails: HouseKeepingDetails.fromJson(json['houseKeepingDetails']),
    );
  }
}

class HouseKeepingDetails {
  final int totalRoomsToClean;
  final int completedCleaning;
  final double completedPercentage;
  final int pendingCleaning;
  final int cleaningInProgress;
  final int notStarted;
  final int outOfOrder;
  final int clean;
  final int inProgress;
  final int dirty;
  final int maintenance;
  final List<LiveProgressBoard> liveProgressBoards;

  HouseKeepingDetails({
    required this.totalRoomsToClean,
    required this.completedCleaning,
    required this.completedPercentage,
    required this.pendingCleaning,
    required this.cleaningInProgress,
    required this.notStarted,
    required this.outOfOrder,
    required this.clean,
    required this.inProgress,
    required this.dirty,
    required this.maintenance,
    required this.liveProgressBoards,
  });

  factory HouseKeepingDetails.fromJson(Map<String, dynamic> json) {
    return HouseKeepingDetails(
      totalRoomsToClean: json['totalRoomsToClean'] ?? 0,
      completedCleaning: json['completedCleaning'] ?? 0,
      completedPercentage: (json['completedPercentage'] as num).toDouble(),
      pendingCleaning: json['pendingCleaning'] ?? 0,
      cleaningInProgress: json['cleaningInProgress'] ?? 0,
      notStarted: json['notStarted'] ?? 0,
      outOfOrder: json['outOfOrder'] ?? 0,
      clean: json['clean'] ?? 0,
      inProgress: json['inProgress'] ?? 0,
      dirty: json['dirty'] ?? 0,
      maintenance: json['maintenance'] ?? 0,
      liveProgressBoards: (json['liveProgressBoards'] as List<dynamic>? ?? [])
          .map((e) => LiveProgressBoard.fromJson(e))
          .toList(),
    );
  }
}

class LiveProgressBoard {
  final int houseKeepingId;
  final int roomTypeId;
  final String roomTypeName;
  final int roomId;
  final String roomNumber;
  final int roomStatusId;
  final String roomStatus;
  final String reportedBy;
  final bool isMaintenance;
  final int? assignedTechnician;
  final String assignedTechnicianName;
  final String scheduleDate;
  final String specialRequest;

  LiveProgressBoard({
    required this.houseKeepingId,
    required this.roomTypeId,
    required this.roomTypeName,
    required this.roomId,
    required this.roomNumber,
    required this.roomStatusId,
    required this.roomStatus,
    required this.reportedBy,
    required this.isMaintenance,
    required this.assignedTechnician,
    required this.assignedTechnicianName,
    required this.scheduleDate,
    required this.specialRequest,
  });

  factory LiveProgressBoard.fromJson(Map<String, dynamic> json) {
    return LiveProgressBoard(
      houseKeepingId: json['houseKeepingId'] ?? 0,
      roomTypeId: json['roomTypeId'] ?? 0,
      roomTypeName: json['roomTypeName'] ?? '',
      roomId: json['roomId'] ?? 0,
      roomNumber: json['roomNumber'] ?? '',
      roomStatusId: json['roomStatusId'] ?? 0,
      roomStatus: json['roomStatus'] ?? '',
      reportedBy: json['reportedBy'] ?? '',
      isMaintenance: json['isMaintenance'] ?? false,
      assignedTechnician: json['assignedTechnician'],
      assignedTechnicianName: json['assignedTechnicianName'] ?? '',
      scheduleDate: json['scheduleDate'] ?? '',
      specialRequest: json['specialRequest'] ?? '',
    );
  }
}
