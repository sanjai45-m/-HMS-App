class RoomSeparatedBookingRequest {
  final int page;
  final int limit;
  final int? customerId;
  final int? agentId;
  final bool? onlyCheckedIn;
  final List<int>? bookingStatusId;
  final String? arrivalDate;
  final String? departureDate;
  final int? branchId;
  final String? orderBy;
  final String? order;
  final bool? status;
  final bool? getAll;

  RoomSeparatedBookingRequest({
    required this.page,
    required this.limit,
    this.customerId,
    this.agentId,
    this.onlyCheckedIn,
    this.bookingStatusId,
    this.arrivalDate,
    this.departureDate,
    this.branchId,
    this.orderBy,
    this.order,
    this.status,
    this.getAll,
  });

  Map<String, dynamic> toJson() {
    final filter = <String, dynamic>{};

    if (customerId != null) filter["customerId"] = customerId;
    if (onlyCheckedIn != null) filter["onlyCheckedIn"] = onlyCheckedIn;
    if (agentId != null) filter["agentId"] = agentId;
    if (bookingStatusId != null && bookingStatusId!.isNotEmpty) {
      filter["bookingStatusId"] = bookingStatusId;
    }
    if (arrivalDate != null) filter["arrivalDate"] = arrivalDate;
    if (departureDate != null) filter["departureDate"] = departureDate;
    if (branchId != null) filter["branchId"] = branchId;
    if (orderBy != null) filter["orderBy"] = orderBy;
    if (order != null) filter["order"] = order;
    if (status != null) filter["status"] = status;
    if (getAll != null) filter["getAll"] = getAll;

    return {
      "pagination": {
        "page": page,
        "limit": limit,
      },
      "filter": filter,
    };
  }
}
