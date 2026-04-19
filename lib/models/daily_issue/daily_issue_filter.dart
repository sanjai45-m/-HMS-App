
class DailyIssueFilter {
  final Filter? filter;
  final Pagination? pagination;

  DailyIssueFilter({
    this.filter,
    this.pagination,
  });

  factory DailyIssueFilter.fromJson(Map<String, dynamic> json) => DailyIssueFilter(
    filter: json["filter"] == null ? null : Filter.fromJson(json["filter"]),
    pagination: json["pagination"] == null ? null : Pagination.fromJson(json["pagination"]),
  );

  Map<String, dynamic> toJson() => {
    "filter": filter?.toJson(),
    "pagination": pagination?.toJson(),
  };
}

class Filter {
  final String? order;
  final String? orderBy;
  final String? search;
  final bool? getAll;
  final DateTime? fromDate;
  final DateTime? toDate;

  Filter({
    this.order,
    this.orderBy,
    this.search,
    this.getAll,
    this.fromDate,
    this.toDate,
  });

  factory Filter.fromJson(Map<String, dynamic> json) => Filter(
    order: json["order"],
    orderBy: json["orderBy"],
    search: json["search"],
    getAll: json["getAll"],
    fromDate: json["fromDate"] == null ? null : DateTime.parse(json["fromDate"]),
    toDate: json["toDate"] == null ? null : DateTime.parse(json["toDate"]),
  );

  Map<String, dynamic> toJson() => {
    "order": order,
    "orderBy": orderBy,
    "search": search,
    "getAll": getAll,
    "fromDate": fromDate?.toIso8601String(),
    "toDate": toDate?.toIso8601String(),
  };
}

class Pagination {
  final int? page;
  final int? limit;

  Pagination({
    this.page,
    this.limit,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) => Pagination(
    page: json["page"],
    limit: json["limit"],
  );

  Map<String, dynamic> toJson() => {
    "page": page,
    "limit": limit,
  };
}
