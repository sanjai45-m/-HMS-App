class CreateAmenityModel {
  final String amenityName;
  final String description;

  CreateAmenityModel({
    required this.amenityName,
    required this.description,
  });

  Map<String, dynamic> toJson() {
    return {
      'AmenityName': amenityName,
      'Description': description,
    };
  }
}

class AmenityResponse {
  final String message;
  final StoreAmenity storeAmenities;

  AmenityResponse({required this.message, required this.storeAmenities});

  factory AmenityResponse.fromJson(Map<String, dynamic> json) {
    return AmenityResponse(
      message: json['message'] ?? '',
      storeAmenities: StoreAmenity.fromJson(json['soreAmenities']),
    );
  }
}

class StoreAmenity {
  final int amenitiesId;
  final String amenityCode;
  final String aminityName;
  final String amenityImage;
  final String description;

  StoreAmenity({
    required this.amenitiesId,
    required this.amenityCode,
    required this.aminityName,
    required this.amenityImage,
    required this.description,
  });

  factory StoreAmenity.fromJson(Map<String, dynamic> json) {
    return StoreAmenity(
      amenitiesId: json['amenitiesId'] ?? 0,
      amenityCode: json['amenityCode'] ?? '',
      aminityName: json['aminityName'] ?? '',
      amenityImage: json['amenityImage'] ?? '',
      description: json['description'] ?? '',
    );
  }
}
