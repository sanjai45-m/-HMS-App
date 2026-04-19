class ServiceRequestModel {
  final ServiceFilter filter;
  final int page;
  final int limit;

  ServiceRequestModel({
    required this.filter,
    required this.page,
    required this.limit,
  });

  Map<String, dynamic> toJson() {
    return {
      "filter": filter.toJson(),
      "pagination": {"page": page, "limit": limit}
    };
  }
}

class ServiceFilter {
  final bool? status;
  final bool? getAll;
  final bool? isFreeService;
  final String? search;
  final int? serviceCategoryId;
  final String? orderBy;
  final String? order;
  final String? fromDate;
  final String? toDate;


  ServiceFilter(this.status, this.getAll, this.isFreeService, this.search,
      this.serviceCategoryId, this.orderBy, this.order, this.fromDate,
      this.toDate);

  Map<String, dynamic> toJson() {
    return {
      if (status != null)  "status": status,
      if (getAll != null)  "getAll": getAll,
      if (isFreeService != null)  "isFreeService": isFreeService,
      if (search != null)  "search": search,
      if (serviceCategoryId != null)  "serviceCategoryId": serviceCategoryId,
      if (orderBy != null)   "orderBy": orderBy,
      if (order != null)  "order": order,
      if (fromDate != null)  "fromDate": fromDate,
      if (toDate != null)  "toDate": toDate,
    };
  }


}
