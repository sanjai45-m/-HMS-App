class CityResponse {
  final bool success;
  final String message;
  final List<CityData> data;

  CityResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory CityResponse.fromJson(Map<String, dynamic> json) {
    return CityResponse(
      success: json['success'],
      message: json['message'],
      data: (json['data'] as List)
          .map((e) => CityData.fromJson(e))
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

class CityData {
  final int cityId;
  final String cityName;
  final String cityCode;
  final String? description;
  final String cityImage;
  final bool status;
  final String? createdDate;
  final String? updatedDate;

  final int countryId;
  final String countryName;
  final String countryCode;
  final String countryImage;

  final int stateId;
  final String stateName;
  final String stateCode;
  final String stateImage;

  CityData({
    required this.cityId,
    required this.cityName,
    required this.cityCode,
    this.description,
    required this.cityImage,
    required this.status,
    this.createdDate,
    this.updatedDate,
    required this.countryId,
    required this.countryName,
    required this.countryCode,
    required this.countryImage,
    required this.stateId,
    required this.stateName,
    required this.stateCode,
    required this.stateImage,
  });

  factory CityData.fromJson(Map<String, dynamic> json) {
    return CityData(
      cityId: json['cityId'],
      cityName: json['cityName'] ?? '',
      cityCode: json['cityCode'] ?? '',
      description: json['description'],
      cityImage: json['cityImage'] ?? '',
      status: json['status'] ?? false,
      createdDate: json['createdDate'],
      updatedDate: json['updatedDate'],
      countryId: json['countryId'],
      countryName: json['countryName'] ?? '',
      countryCode: json['countryCode'] ?? '',
      countryImage: json['countryImage'] ?? '',
      stateId: json['stateId'],
      stateName: json['stateName'] ?? '',
      stateCode: json['stateCode'] ?? '',
      stateImage: json['stateImage'] ?? '',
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
      'countryId': countryId,
      'countryName': countryName,
      'countryCode': countryCode,
      'countryImage': countryImage,
      'stateId': stateId,
      'stateName': stateName,
      'stateCode': stateCode,
      'stateImage': stateImage,
    };
  }
}
