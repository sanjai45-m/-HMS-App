class LaundryServiceModel {
  bool? status;
  String? message;
  List<LaundryServiceData>? data;

  LaundryServiceModel({this.status, this.message, this.data});

  LaundryServiceModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    if (json['data'] != null) {
      data = <LaundryServiceData>[];
      json['data'].forEach((v) {
        data!.add(LaundryServiceData.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['message'] = message;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class LaundryServiceData {
  int? laundryServiceId;
  String? laundryServiceName;
  int? status;

  LaundryServiceData({this.laundryServiceId, this.laundryServiceName, this.status});

  LaundryServiceData.fromJson(Map<String, dynamic> json) {
    laundryServiceId = json['laundryServiceId'];
    laundryServiceName = json['laundryServiceName'];
    status = json['status'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['laundryServiceId'] = laundryServiceId;
    data['laundryServiceName'] = laundryServiceName;
    data['status'] = status;
    return data;
  }
}