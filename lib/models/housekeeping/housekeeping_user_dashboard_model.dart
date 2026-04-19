class HouseKeepingDashboardResponse {
  final HouseKeepingDetails details;

  HouseKeepingDashboardResponse({required this.details});

  factory HouseKeepingDashboardResponse.fromJson(Map<String, dynamic> json) {
    return HouseKeepingDashboardResponse(
      details: HouseKeepingDetails.fromJson(json['details']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'details': details.toJson(),
    };
  }
}

class HouseKeepingDetails {
  final HouseKeepingRoleDashboard houseKeepingRoleDashboard;

  HouseKeepingDetails({required this.houseKeepingRoleDashboard});

  factory HouseKeepingDetails.fromJson(Map<String, dynamic> json) {
    return HouseKeepingDetails(
      houseKeepingRoleDashboard: HouseKeepingRoleDashboard.fromJson(json['houseKeepingRoleDashboard']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'houseKeepingRoleDashboard': houseKeepingRoleDashboard.toJson(),
    };
  }
}

class HouseKeepingRoleDashboard {
  final int availableforSelfAssignCount;
  final int assignedRoomsCount;
  final int inProgressCount;
  final int completedCount;
  final List<RecentHouseKeepingTask> recentHouseKeepingTasks;
  final List<HouseKeepingRoom> availableForSelfAssignRooms;
  final List<HouseKeepingRoom> inProgressData;
  final List<HouseKeepingRoom> completedTask;
  final List<HouseKeepingRoom> myTasks;

  HouseKeepingRoleDashboard({
    required this.availableforSelfAssignCount,
    required this.assignedRoomsCount,
    required this.inProgressCount,
    required this.completedCount,
    required this.recentHouseKeepingTasks,
    required this.availableForSelfAssignRooms,
    required this.inProgressData,
    required this.completedTask,
    required this.myTasks,
  });

  factory HouseKeepingRoleDashboard.fromJson(Map<String, dynamic> json) {
    return HouseKeepingRoleDashboard(
      availableforSelfAssignCount: json['availableforSelfAssignCount'] ?? 0,
      assignedRoomsCount: json['assignedRoomsCount'] ?? 0,
      inProgressCount: json['inProgressCount'] ?? 0,
      completedCount: json['completedCount'] ?? 0,
      recentHouseKeepingTasks: (json['recentHouseKeepingTasks'] as List?)?.map((e) => RecentHouseKeepingTask.fromJson(e)).toList() ?? [],
      availableForSelfAssignRooms: (json['availableForSelfAssignRooms'] as List?)?.map((e) => HouseKeepingRoom.fromJson(e)).toList() ?? [],
      inProgressData: (json['inProgressData'] as List?)?.map((e) => HouseKeepingRoom.fromJson(e)).toList() ?? [],
      completedTask: (json['completedTask'] as List?)?.map((e) => HouseKeepingRoom.fromJson(e)).toList() ?? [],
      myTasks: (json['myTasks'] as List?)?.map((e) => HouseKeepingRoom.fromJson(e)).toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'availableforSelfAssignCount': availableforSelfAssignCount,
      'assignedRoomsCount': assignedRoomsCount,
      'inProgressCount': inProgressCount,
      'completedCount': completedCount,
      'recentHouseKeepingTasks': recentHouseKeepingTasks.map((e) => e.toJson()).toList(),
      'availableForSelfAssignRooms': availableForSelfAssignRooms.map((e) => e.toJson()).toList(),
      'inProgressData': inProgressData.map((e) => e.toJson()).toList(),
      'completedTask': completedTask.map((e) => e.toJson()).toList(),
      'myTasks': myTasks.map((e) => e.toJson()).toList(),
    };
  }
}

class HouseKeepingRoom {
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

  HouseKeepingRoom({
    required this.houseKeepingId,
    required this.roomTypeId,
    required this.roomTypeName,
    required this.roomId,
    required this.roomNumber,
    required this.roomStatusId,
    required this.roomStatus,
    required this.reportedBy,
    required this.isMaintenance,
    this.assignedTechnician,
    required this.assignedTechnicianName,
    required this.scheduleDate,
    required this.specialRequest,
  });

  factory HouseKeepingRoom.fromJson(Map<String, dynamic> json) {
    return HouseKeepingRoom(
      houseKeepingId: json['houseKeepingId'],
      roomTypeId: json['roomTypeId'],
      roomTypeName: json['roomTypeName'],
      roomId: json['roomId'],
      roomNumber: json['roomNumber'],
      roomStatusId: json['roomStatusId'],
      roomStatus: json['roomStatus'],
      reportedBy: json['reportedBy'],
      isMaintenance: json['isMaintenance'],
      assignedTechnician: json['assignedTechnician'],
      assignedTechnicianName: json['assignedTechnicianName'],
      scheduleDate: json['scheduleDate'],
      specialRequest: json['specialRequest'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'houseKeepingId': houseKeepingId,
      'roomTypeId': roomTypeId,
      'roomTypeName': roomTypeName,
      'roomId': roomId,
      'roomNumber': roomNumber,
      'roomStatusId': roomStatusId,
      'roomStatus': roomStatus,
      'reportedBy': reportedBy,
      'isMaintenance': isMaintenance,
      'assignedTechnician': assignedTechnician,
      'assignedTechnicianName': assignedTechnicianName,
      'scheduleDate': scheduleDate,
      'specialRequest': specialRequest,
    };
  }
}

class RecentHouseKeepingTask {
  final int roomId;
  final String roomNumber;
  final String description;
  final String date;

  RecentHouseKeepingTask(
  {
    required this.roomId,
    required this.roomNumber,
    required this.description,
    required this.date,
 }
  );

  Map<String, dynamic> toJson() {
    return {
      "roomId": roomId,
      "roomNumber": roomNumber,
      "description": description,
      "date": date,
    };
  }

  factory RecentHouseKeepingTask.fromJson(Map<String, dynamic> json) {
    return RecentHouseKeepingTask(
      roomId: json["roomId"],
      roomNumber: json["roomNumber"],
      description: json["description"],
      date: json["date"],);
  }



}
