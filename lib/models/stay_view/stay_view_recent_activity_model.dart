class StayViewRecentActivityRequest {
  final int page;
  final int limit;
  final int? roomId;

  StayViewRecentActivityRequest({
    required this.page,
    required this.limit,
    this.roomId,
  });

  Map<String, dynamic> toJson() {
    final filter = <String, dynamic>{};

    if (roomId != null) {
      filter["roomId"] = roomId;
    }

    return {
      "pagination": {
        "page": page,
        "limit": limit,
      },
      "filter": filter,
    };
  }
}

class StayViewRecentActivityResponse {
  final List<RecentActivityItem> activity;
  final StayViewRecentActivityPagination pagination;

  StayViewRecentActivityResponse({
    required this.activity,
    required this.pagination,
  });

  factory StayViewRecentActivityResponse.fromJson(Map<String, dynamic> json) {
    return StayViewRecentActivityResponse(
      activity: (json['date'] as List<dynamic>?)
          ?.map((item) => RecentActivityItem.fromJson(item))
          .toList() ?? [],
      pagination: StayViewRecentActivityPagination.fromJson(json['pagination']),
    );
  }
}

class StayViewRecentActivityPagination {
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  StayViewRecentActivityPagination({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory StayViewRecentActivityPagination.fromJson(Map<String, dynamic> json) {
    return StayViewRecentActivityPagination(
      total: json['total'] ?? 0,
      page: json['page'] ?? 0,
      limit: json['limit'] ?? 0,
      totalPages: json['totalPages'] ?? 0,
    );
  }
}

class RecentActivityItem {
  final int activityId;
  final int roomId;
  final String roomNo;
  final String description;
  final DateTime activityDate;

  RecentActivityItem({
    required this.activityId,
    required this.roomId,
    required this.roomNo,
    required this.description,
    required this.activityDate,
  });

  factory RecentActivityItem.fromJson(Map<String, dynamic> json) {
    return RecentActivityItem(
      activityId: json['activityId'] ?? 0,
      roomId: json['roomId'] ?? 0,
      roomNo: json['roomNo'] ?? '',
      description: json['description'] ?? '',
      activityDate: DateTime.parse(json['activityDate']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'activityId': activityId,
      'roomId': roomId,
      'roomNo': roomNo,
      'description': description,
      'activityDate': activityDate.toIso8601String(),
    };
  }
}
