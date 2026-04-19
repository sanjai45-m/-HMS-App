class RoomOccupancyResponse {
  final List<RoomOccupancyDistribution> roomOccupancyDistributions;
  final List<RoomTypeStatusCountDto> roomTypeStatusCountDtos;

  RoomOccupancyResponse({
    required this.roomOccupancyDistributions,
    required this.roomTypeStatusCountDtos,
  });

  factory RoomOccupancyResponse.fromJson(Map<String, dynamic> json) {
    return RoomOccupancyResponse(
      roomOccupancyDistributions: (json['roomOccupancyDistributions'] as List)
          .map((e) => RoomOccupancyDistribution.fromJson(e))
          .toList(),
      roomTypeStatusCountDtos: (json['roomTypeStatusCountDtos'] as List)
          .map((e) => RoomTypeStatusCountDto.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'roomOccupancyDistributions':
      roomOccupancyDistributions.map((e) => e.toJson()).toList(),
      'roomTypeStatusCountDtos':
      roomTypeStatusCountDtos.map((e) => e.toJson()).toList(),
    };
  }
}

class RoomOccupancyDistribution {
  final String roomStatus;
  final int count;
  final double percentage;

  RoomOccupancyDistribution({
    required this.roomStatus,
    required this.count,
    required this.percentage,
  });

  factory RoomOccupancyDistribution.fromJson(Map<String, dynamic> json) {
    return RoomOccupancyDistribution(
      roomStatus: json['roomStatus'] ?? '',
      count: json['count'] ?? 0,
      percentage: (json['percentage'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'roomStatus': roomStatus,
      'count': count,
      'percentage': percentage,
    };
  }
}

class RoomTypeStatusCountDto {
  final String roomTypeName;
  final String roomStatus;
  final int count;

  RoomTypeStatusCountDto({
    required this.roomTypeName,
    required this.roomStatus,
    required this.count,
  });

  factory RoomTypeStatusCountDto.fromJson(Map<String, dynamic> json) {
    return RoomTypeStatusCountDto(
      roomTypeName: json['roomTypeName'] ?? '',
      roomStatus: json['roomStatus'] ?? '',
      count: json['count'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'roomTypeName': roomTypeName,
      'roomStatus': roomStatus,
      'count': count,
    };
  }
}
