class OtaRoomAvailabilityModel{
  final int roomTypeId;
  final String startDate;
  final String endDate;
  final int roomCount;

  OtaRoomAvailabilityModel({
    required this.roomTypeId, required this.startDate, required this.endDate,
    required this.roomCount
});

  Map<String, dynamic> toJson() {
    return {
      "roomTypeId": roomTypeId,
      "startDate": startDate,
      "endDate": endDate,
      "roomCount": roomCount,
    };
  }


}