
import 'dart:convert';

DriverLogRequestFIlter driverlogRequestJson(String str) => DriverLogRequestFIlter.fromJson(json.decode(str));

String driverlogJson(DriverLogRequestFIlter data) => json.encode(data.toJson());

class DriverLogRequestFIlter {
  DriverlogFIlter filter;
  DriverLogPaginaltion pagination;

  DriverLogRequestFIlter({
    required this.filter,
    required this.pagination,
  });

  factory DriverLogRequestFIlter.fromJson(Map<String, dynamic> json) => DriverLogRequestFIlter(
    filter: DriverlogFIlter.fromJson(json["filter"]),
    pagination: DriverLogPaginaltion.fromJson(json["pagination"]),
  );

  Map<String, dynamic> toJson() => {
    "filter": filter.toJson(),
    "pagination": pagination.toJson(),
  };
}

class DriverlogFIlter {
  String? order;
  String? orderBy;
  String? driverLogStatus;
  String? search;
  bool getAll;
  DateTime? fromDate;
  DateTime? toDate;

  DriverlogFIlter({
    required this.order,
    required this.orderBy,
    required this.driverLogStatus,
    required this.search,
    required this.getAll,
    required this.fromDate,
    required this.toDate,
  });

  factory DriverlogFIlter.fromJson(Map<String, dynamic> json) => DriverlogFIlter(
    order: json["order"],
    orderBy: json["orderBy"],
    driverLogStatus: json["driverLogStatus"],
    search: json["search"],
    getAll: json["getAll"],
    fromDate: DateTime.parse(json["fromDate"]),
    toDate: DateTime.parse(json["toDate"]),
  );

  Map<String, dynamic> toJson() => {
    "order": order,
    "orderBy": orderBy,
    "driverLogStatus": driverLogStatus,
    "search": search,
    "getAll": getAll,
    "fromDate": fromDate?.toIso8601String(),
    "toDate": toDate?.toIso8601String(),
  };
}

class DriverLogPaginaltion {
  int page;
  int limit;

  DriverLogPaginaltion({
    required this.page,
    required this.limit,
  });

  factory DriverLogPaginaltion.fromJson(Map<String, dynamic> json) => DriverLogPaginaltion(
    page: json["page"],
    limit: json["limit"],
  );

  Map<String, dynamic> toJson() => {
    "page": page,
    "limit": limit,
  };
}
