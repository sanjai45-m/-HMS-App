class AssignTechnicianModel {
  final int houseKeepingId;
  final int userId;

  AssignTechnicianModel({
    required this.houseKeepingId,
    required this.userId,
  });

  Map<String, dynamic> toJson() {
    return {
      'houseKeepingId': houseKeepingId,
      'userId': userId,
    };
  }
}