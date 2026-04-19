class GetVendorListModel {
  PaginationRequestVendor? paginationRequest;
  VendorFilter? vendorFilter;

  GetVendorListModel({this.paginationRequest, this.vendorFilter});

  GetVendorListModel.fromJson(Map<String, dynamic> json) {
    paginationRequest = json['paginationRequest'] != null
        ? new PaginationRequestVendor.fromJson(json['paginationRequest'])
        : null;
    vendorFilter = json['vendorFilter'] != null
        ? new VendorFilter.fromJson(json['vendorFilter'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.paginationRequest != null) {
      data['paginationRequest'] = this.paginationRequest!.toJson();
    }
    if (this.vendorFilter != null) {
      data['vendorFilter'] = this.vendorFilter!.toJson();
    }
    return data;
  }
}

class PaginationRequestVendor {
  int? page;
  int? limit;

  PaginationRequestVendor({this.page, this.limit});

  PaginationRequestVendor.fromJson(Map<String, dynamic> json) {
    page = json['page'];
    limit = json['limit'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['page'] = this.page;
    data['limit'] = this.limit;
    return data;
  }
}

class VendorFilter {
  String? search;
  String? orderBy;
  String? order;
  bool? getAll;
  bool? status;

  VendorFilter({
    this.search,
    this.orderBy,
    this.order,
    this.getAll,
    this.status,
  });

  VendorFilter.fromJson(Map<String, dynamic> json) {
    search = json['search'];
    orderBy = json['orderBy'];
    order = json['order'];
    getAll = json['getAll'];
    status = json['status'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['search'] = this.search;
    data['orderBy'] = this.orderBy;
    data['order'] = this.order;
    data['getAll'] = this.getAll;
    data['status'] = this.status;
    return data;
  }
}
