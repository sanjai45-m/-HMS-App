class DashboardModel {
  final DashboardDetails details;

  DashboardModel({required this.details});

  factory DashboardModel.fromJson(Map<String, dynamic> json) {
    return DashboardModel(details: DashboardDetails.fromJson(json['details']));
  }
}

class DashboardDetails {
  final int todayBookings;
  final int yetToCheckinToday;
  final int upcomingBookings;
  final int todayCheckout;
  final double occupencyRate;
  final int occupied;
  final double guestSatisfaction;
  final int reviewCount;
  final int? activeorders;
  final StayDetails? stayDetails;
  final int completedCheckout;

  DashboardDetails({
    required this.todayBookings,
    required this.yetToCheckinToday,
    required this.upcomingBookings,
    required this.todayCheckout,
    required this.occupencyRate,
    required this.occupied,
    required this.guestSatisfaction,
    required this.reviewCount,
    this.activeorders,
    this.stayDetails,
    required this.completedCheckout,
  });

  factory DashboardDetails.fromJson(Map<String, dynamic> json) {
    return DashboardDetails(
      todayBookings: json['todayBookings'] ?? 0,
      yetToCheckinToday: json['yetToCheckinToday'] ?? 0,
      upcomingBookings: json['upcomingBookings'] ?? 0,
      todayCheckout: json['todayCheckout'] ?? 0,
      occupencyRate: (json['occupencyRate'] ?? 0).toDouble(),
      occupied: json['occupied'] ?? 0,
      guestSatisfaction: (json['guestSatisfaction'] ?? 0).toDouble(),
      reviewCount: json['reviewCount'] ?? 0,
      activeorders: json['activeorders'] ?? 0,
      stayDetails: json['stayDetails'] != null
          ? StayDetails.fromJson(json['stayDetails'])
          : null,
      completedCheckout: json['completedCheckout'] ?? 0,
    );
  }
}

class StayDetails {
  final int total;
  final int occupied;
  final int dirty;
  final int maintenance;
  final int reserved;
  final int clean;
  final int vip;
  final int agent;
  final int cancelled;
  final int stayOver;

  StayDetails({
    required this.total,
    required this.occupied,
    required this.dirty,
    required this.maintenance,
    required this.reserved,
    required this.clean,
    required this.vip,
    required this.agent,
    required this.cancelled,
    required this.stayOver,
  });

  factory StayDetails.fromJson(Map<String, dynamic> json) {
    return StayDetails(
      total: json['total'] ?? 0,
      occupied: json['occupied'] ?? 0,
      dirty: json['dirty'] ?? 0,
      maintenance: json['maintenance'] ?? 0,
      reserved: json['reserved'] ?? 0,
      clean: json['clean'] ?? 0,
      vip: json['vip'] ?? 0,
      agent: json['agent'] ?? 0,
      cancelled: json['cancelled'] ?? 0,
      stayOver: json['stayOver'] ?? 0,
    );
  }
}

