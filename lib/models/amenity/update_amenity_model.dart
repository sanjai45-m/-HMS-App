class UpdateAmenityModel {
  final String amenityName;
  final String description;
  final bool status;

  UpdateAmenityModel({
    required this.amenityName,
    required this.description,
    required this.status,
  });

  Map<String, dynamic> toJson() {
    return {
      'AmenityName': amenityName,
      'Description': description,
      'Status': status,
    };
  }
}

class UpdateAmenityResponse {
  final String message;
  final UpdatedStoreAmenity storeAmenities;

  UpdateAmenityResponse({required this.message, required this.storeAmenities});

  factory UpdateAmenityResponse.fromJson(Map<String, dynamic> json) {
    return UpdateAmenityResponse(
      message: json['message'] ?? '',
      storeAmenities: UpdatedStoreAmenity.fromJson(json['soreAmenities']),
    );
  }
}

class UpdatedStoreAmenity {
  final int storeAmenitiesId;
  final String aminityName;
  final String amenityImage;
  final String description;

  UpdatedStoreAmenity({
    required this.storeAmenitiesId,
    required this.aminityName,
    required this.amenityImage,
    required this.description,
  });

  factory UpdatedStoreAmenity.fromJson(Map<String, dynamic> json) {
    return UpdatedStoreAmenity(
      storeAmenitiesId: json['storeAmenitiesId'] ?? 0,
      aminityName: json['aminityName'] ?? '',
      amenityImage: json['amenityImage'] ?? '',
      description: json['description'] ?? '',
    );
  }
}
