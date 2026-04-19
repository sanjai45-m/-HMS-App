class GetAllRoomTypeRequest {
  final PaginationRequest pagination;
  final RoomTypeFilter filter;

  GetAllRoomTypeRequest({required this.pagination, required this.filter});

  Map<String, dynamic> toJson() {
    return {'pagination': pagination.toJson(), 'filter': filter.toJson()};
  }
}

class PaginationRequest {
  final int page;
  final int limit;
  final String? searchTerm;
  final String? orderBy;
  final String? order;
  final bool getAll;

  PaginationRequest({
    required this.page,
    required this.limit,
    this.searchTerm,
    this.orderBy,
    this.order,
    this.getAll = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'page': page,
      'limit': limit,
      'searchTerm': searchTerm,
      'orderBy': orderBy,
      'order': order,
      'getAll': getAll,
    };
  }
}

class RoomTypeFilter {
  final int? roomTypeId;
  final int? branchId;
  final bool? status;
  final String? searchTerm;
  final String? fromDate;
  final String? toDate;
  final String? orderBy;
  final String? order;
  final bool getAll;

  RoomTypeFilter({
    this.roomTypeId,
    this.branchId,
    this.status,
    this.searchTerm,
    this.fromDate,
    this.toDate,
    this.orderBy,
    this.order,
    this.getAll = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'roomTypeId': roomTypeId,
      'branchId': branchId,
      'status': status,
      'searchTerm': searchTerm,
      'fromDate': fromDate,
      'toDate': toDate,
      'orderBy': orderBy,
      'order': order,
      'getAll': getAll,
    };
  }
}
