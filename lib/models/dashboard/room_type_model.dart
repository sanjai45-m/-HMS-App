class RoomTypePerformance {
  int roomTypeId;
  String roomTypeName;
  int bookingCount;
  double percentage;

  RoomTypePerformance({
    required this.roomTypeId,
    required this.roomTypeName,
    required this.bookingCount,
    required this.percentage,
  });

  // Factory constructor to create a RoomTypePerformance from JSON
  factory RoomTypePerformance.fromJson(Map<String, dynamic> json) {
    return RoomTypePerformance(
      roomTypeId: json['roomTypeId'],
      roomTypeName: json['roomTypeName'],
      bookingCount: json['bookingCount'],
      percentage: (json['percentage'] as num).toDouble(),
    );
  }

  // Convert RoomTypePerformance object to JSON
  Map<String, dynamic> toJson() {
    return {
      'roomTypeId': roomTypeId,
      'roomTypeName': roomTypeName,
      'bookingCount': bookingCount,
      'percentage': percentage,
    };
  }
}

class RoomPerformanceDetails {
  double all;
  List<RoomTypePerformance> roomTypePerformance;

  RoomPerformanceDetails({
    required this.all,
    required this.roomTypePerformance,
  });

  // Factory constructor to create RoomPerformanceDetails from JSON
  factory RoomPerformanceDetails.fromJson(Map<String, dynamic> json) {
    return RoomPerformanceDetails(
      all: (json['all'] as num).toDouble(),
      roomTypePerformance: (json['roomTypePerformance'] as List)
          .map((performance) => RoomTypePerformance.fromJson(performance))
          .toList(),
    );
  }

  // Convert RoomPerformanceDetails object to JSON
  Map<String, dynamic> toJson() {
    return {
      'all': all,
      'roomTypePerformance': roomTypePerformance.map((performance) => performance.toJson()).toList(),
    };
  }
}

class RoomPerformanceResponse {
  RoomPerformanceDetails details;

  RoomPerformanceResponse({
    required this.details,
  });

  // Factory constructor to create RoomPerformanceResponse from JSON
  factory RoomPerformanceResponse.fromJson(Map<String, dynamic> json) {
    return RoomPerformanceResponse(
      details: RoomPerformanceDetails.fromJson(json['details']),
    );
  }

  // Convert RoomPerformanceResponse object to JSON
  Map<String, dynamic> toJson() {
    return {
      'details': details.toJson(),
    };
  }
}

// Helper function to parse RoomPerformanceResponse from JSON
RoomPerformanceResponse roomPerformanceResponseFromJson(Map<String, dynamic> json) {
  return RoomPerformanceResponse.fromJson(json);
}

// Helper function to parse a list of RoomTypePerformance from JSON
List<RoomTypePerformance> roomTypePerformanceListFromJson(List<dynamic> jsonList) {
  return jsonList.map((json) => RoomTypePerformance.fromJson(json)).toList();
}