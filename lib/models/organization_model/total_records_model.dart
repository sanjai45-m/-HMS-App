class TotalRecords {
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  TotalRecords({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory TotalRecords.fromJson(Map<String, dynamic> json) {
    return TotalRecords(
      total: json['total'] ?? 0,
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 10,
      totalPages: json['totalPages'] ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total': total,
      'page': page,
      'limit': limit,
      'totalPages': totalPages,
    };
  }

  bool get hasNextPage => page < totalPages;
  bool get hasPreviousPage => page > 1;
  int get startIndex => (page - 1) * limit + 1;
  int get endIndex => page * limit > total ? total : page * limit;
}
