class StateResponse {
  final bool success;
  final String message;
  final List<StateData> data;

  StateResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory StateResponse.fromJson(Map<String, dynamic> json) {
    return StateResponse(
      success: json['success'],
      message: json['message'],
      data: (json['data'] as List)
          .map((e) => StateData.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data.map((e) => e.toJson()).toList(),
    };
  }
}

class StateData {
  final int stateId;
  final String stateName;
  final String stateCode;
  final String? description;
  final String stateImage;
  final bool status;
  final List<City> cities;
  final String? createdDate;
  final String? updatedDate;

  StateData({
    required this.stateId,
    required this.stateName,
    required this.stateCode,
    this.description,
    required this.stateImage,
    required this.status,
    required this.cities,
    this.createdDate,
    this.updatedDate,
  });

  factory StateData.fromJson(Map<String, dynamic> json) {
    return StateData(
      stateId: json['stateId'],
      stateName: json['stateName'] ?? '',
      stateCode: json['stateCode'] ?? '',
      description: json['description'],
      stateImage: json['stateImage'] ?? '',
      status: json['status'] ?? false,
      cities: (json['cities'] as List)
          .map((e) => City.fromJson(e))
          .toList(),
      createdDate: json['createdDate'],
      updatedDate: json['updatedDate'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'stateId': stateId,
      'stateName': stateName,
      'stateCode': stateCode,
      'description': description,
      'stateImage': stateImage,
      'status': status,
      'cities': cities.map((e) => e.toJson()).toList(),
      'createdDate': createdDate,
      'updatedDate': updatedDate,
    };
  }
}

class City {
  final int cityId;
  final String cityName;
  final String cityCode;
  final String? description;
  final String cityImage;
  final bool status;
  final String? createdDate;
  final String? updatedDate;

  City({
    required this.cityId,
    required this.cityName,
    required this.cityCode,
    this.description,
    required this.cityImage,
    required this.status,
    this.createdDate,
    this.updatedDate,
  });

  factory City.fromJson(Map<String, dynamic> json) {
    return City(
      cityId: json['cityId'],
      cityName: json['cityName'] ?? '',
      cityCode: json['cityCode'] ?? '',
      description: json['description'],
      cityImage: json['cityImage'] ?? '',
      status: json['status'] ?? false,
      createdDate: json['createdDate'],
      updatedDate: json['updatedDate'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'cityId': cityId,
      'cityName': cityName,
      'cityCode': cityCode,
      'description': description,
      'cityImage': cityImage,
      'status': status,
      'createdDate': createdDate,
      'updatedDate': updatedDate,
    };
  }
}
