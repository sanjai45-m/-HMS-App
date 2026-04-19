class CuisineTypeModel {
  List<Data>? data;

  CuisineTypeModel({this.data});

  CuisineTypeModel.fromJson(Map<String, dynamic> json) {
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
  int? cuisineId;
  String? cuisineName;
  Null description;
  bool? isActive;

  Data({this.cuisineId, this.cuisineName, this.description, this.isActive});

  Data.fromJson(Map<String, dynamic> json) {
    cuisineId = json['cuisineId'];
    cuisineName = json['cuisineName'];
    description = json['description'];
    isActive = json['isActive'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['cuisineId'] = cuisineId;
    data['cuisineName'] = cuisineName;
    data['description'] = description;
    data['isActive'] = isActive;
    return data;
  }
}
