class RestaurantTypeModel {
  List<Data>? data;

  RestaurantTypeModel({this.data});

  RestaurantTypeModel.fromJson(Map<String, dynamic> json) {
    if (json['data'] != null) {
      data = <Data>[];
      json['data'].forEach((v) {
        data!.add(Data.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Data {
  int? restaurantTypeId;
  String? typeName;
  String? description;
  bool? isActive;

  Data({this.restaurantTypeId, this.typeName, this.description, this.isActive});

  Data.fromJson(Map<String, dynamic> json) {
    restaurantTypeId = json['restaurantTypeId'];
    typeName = json['typeName'];
    description = json['description'];
    isActive = json['isActive'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['restaurantTypeId'] = restaurantTypeId;
    data['typeName'] = typeName;
    data['description'] = description;
    data['isActive'] = isActive;
    return data;
  }
}
