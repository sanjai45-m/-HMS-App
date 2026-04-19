class OrganizationFilter {
  final bool? status;
  final String? searchTerm;
  final DateTime? fromDate;
  final DateTime? toDate;
  final String? orderBy;
  final String? order;
  final bool? getAll;

  OrganizationFilter({
    this.status,
    this.searchTerm,
    this.fromDate,
    this.toDate,
    this.orderBy,
    this.order,
    this.getAll,
  });

  factory OrganizationFilter.fromJson(Map<String, dynamic> json) {
    return OrganizationFilter(
      status: json['status'],
      searchTerm: json['searchTerm'],
      fromDate: json['fromDate'] != null
          ? DateTime.parse(json['fromDate'])
          : null,
      toDate: json['toDate'] != null ? DateTime.parse(json['toDate']) : null,
      orderBy: json['orderBy'],
      order: json['order'],
      getAll: json['getAll'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (status != null) 'status': status,
      if (searchTerm != null) 'searchTerm': searchTerm,
      if (fromDate != null) 'fromDate': fromDate!.toIso8601String(),
      if (toDate != null) 'toDate': toDate!.toIso8601String(),
      if (orderBy != null) 'orderBy': orderBy,
      if (order != null) 'order': order,
      if (getAll != null) 'getAll': getAll,
    };
  }

  OrganizationFilter copyWith({
    bool? status,
    String? searchTerm,
    DateTime? fromDate,
    DateTime? toDate,
    String? orderBy,
    String? order,
    bool? getAll,
  }) {
    return OrganizationFilter(
      status: status ?? this.status,
      searchTerm: searchTerm ?? this.searchTerm,
      fromDate: fromDate ?? this.fromDate,
      toDate: toDate ?? this.toDate,
      orderBy: orderBy ?? this.orderBy,
      order: order ?? this.order,
      getAll: getAll ?? this.getAll,
    );
  }
}
