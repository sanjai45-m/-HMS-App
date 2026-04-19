// payroll/room/room_request_model.dart

class RoomRequestModel {
  final Pagination pagination;
  final RoomFilter filter;

  RoomRequestModel({required this.pagination, required this.filter});

  Map<String, dynamic> toJson() => {
    "pagination": pagination.toJson(),
    "filter": filter.toJson(),
  };
}

class Pagination {
  final int page;
  final int limit;

  Pagination({required this.page, required this.limit});

  Map<String, dynamic> toJson() => {"page": page, "limit": limit};
}

class RoomFilter {
  final int? roomId;
  final int? branchId;
  final int? roomTypeId;
  final bool? status;
  final String? searchTerm;
  final String? fromDate;
  final String? toDate;
  final String? orderBy;
  final String? order;
  final bool? getAll;

  RoomFilter({
    this.roomId,
    this.branchId,
    this.roomTypeId,
    this.status,
    this.searchTerm,
    this.fromDate,
    this.toDate,
    this.orderBy,
    this.order,
    this.getAll,
  });

  Map<String, dynamic> toJson() => {
    "roomId": roomId,
    "branchId": branchId,
    "roomTypeId": roomTypeId,
    "status": status,
    "searchTerm": searchTerm,
    "fromDate": fromDate,
    "toDate": toDate,
    "orderBy": orderBy,
    "order": order,
    "getAll": getAll,
  };
}
