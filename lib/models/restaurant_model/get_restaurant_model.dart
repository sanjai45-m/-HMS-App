class GetRestaurantModel {
  PaginationRequest? paginationRequest;
  Restaurantfilter? restaurantfilter;

  GetRestaurantModel({this.paginationRequest, this.restaurantfilter});

  GetRestaurantModel.fromJson(Map<String, dynamic> json) {
    paginationRequest = json['paginationRequest'] != null
        ? PaginationRequest.fromJson(json['paginationRequest'])
        : null;
    restaurantfilter = json['restaurantfilter'] != null
        ? Restaurantfilter.fromJson(json['restaurantfilter'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (paginationRequest != null) {
      data['paginationRequest'] = paginationRequest!.toJson();
    }
    if (restaurantfilter != null) {
      data['restaurantfilter'] = restaurantfilter!.toJson();
    }
    return data;
  }
}

class PaginationRequest {
  int? page;
  int? limit;

  PaginationRequest({this.page, this.limit});

  PaginationRequest.fromJson(Map<String, dynamic> json) {
    page = json['page'];
    limit = json['limit'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['page'] = page;
    data['limit'] = limit;
    return data;
  }
}

class Restaurantfilter {
  int? branchId;
  bool? status;
  String? searchTerm;
  String? fromDate;
  String? toDate;
  String? orderBy;
  String? order;
  bool? getAll;

  Restaurantfilter({
    this.branchId,
    this.status,
    this.searchTerm,
    this.fromDate,
    this.toDate,
    this.orderBy,
    this.order,
    this.getAll,
  });

  Restaurantfilter.fromJson(Map<String, dynamic> json) {
    branchId = json['branchId'];
    status = json['status'];
    searchTerm = json['searchTerm'];
    fromDate = json['fromDate'];
    toDate = json['toDate'];
    orderBy = json['orderBy'];
    order = json['order'];
    getAll = json['getAll'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['branchId'] = branchId;
    data['status'] = status;
    data['searchTerm'] = searchTerm;
    data['fromDate'] = fromDate;
    data['toDate'] = toDate;
    data['orderBy'] = orderBy;
    data['order'] = order;
    data['getAll'] = getAll;
    return data;
  }
}
