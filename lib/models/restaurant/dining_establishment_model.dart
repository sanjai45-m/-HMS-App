// dining_establishment_model.dart
class DiningEstablishment {
  final int establishmentId;
  final int outletId;
  final String outletName;
  final String establishmentName;
  final String contactNumber;
  final String emailAddress;
  final String? establishmentDescription;
  final bool providesRoomService;
  final String businessStartTime;
  final String businessEndTime;
  final String? morningMealStart;
  final String? morningMealEnd;
  final String? middayMealStart;
  final String? middayMealEnd;
  final String? eveningMealStart;
  final String? eveningMealEnd;
  final bool offersBuffet;
  final String? buffetServiceStart;
  final String? buffetServiceEnd;
  final bool isActive;
  final List<EstablishmentCategory> establishmentCategories;
  final List<CulinaryStyle> culinaryStyles;
  final List<BusinessDay> businessDays;
  final List<Facility> facilities;
  final List<EstablishmentImage> establishmentImages;

  DiningEstablishment({
    required this.establishmentId,
    required this.outletId,
    required this.outletName,
    required this.establishmentName,
    required this.contactNumber,
    required this.emailAddress,
    this.establishmentDescription,
    required this.providesRoomService,
    required this.businessStartTime,
    required this.businessEndTime,
    this.morningMealStart,
    this.morningMealEnd,
    this.middayMealStart,
    this.middayMealEnd,
    this.eveningMealStart,
    this.eveningMealEnd,
    required this.offersBuffet,
    this.buffetServiceStart,
    this.buffetServiceEnd,
    required this.isActive,
    required this.establishmentCategories,
    required this.culinaryStyles,
    required this.businessDays,
    required this.facilities,
    required this.establishmentImages,
  });

  factory DiningEstablishment.fromJson(Map<String, dynamic> json) {
    return DiningEstablishment(
      establishmentId: json['restaurantId'] as int,
      outletId: json['branchId'] as int,
      outletName: json['branchName'] as String,
      establishmentName: json['restaurantName'] as String,
      contactNumber: json['mobileNumber'] as String,
      emailAddress: json['email'] as String,
      establishmentDescription: json['description'],
      providesRoomService: json['hasRoomService'] as bool,
      businessStartTime: json['openingTime'] as String,
      businessEndTime: json['closingTime'] as String,
      morningMealStart: json['breakfastStart'],
      morningMealEnd: json['breakfastEnd'],
      middayMealStart: json['lunchStart'],
      middayMealEnd: json['lunchEnd'],
      eveningMealStart: json['dinnerStart'],
      eveningMealEnd: json['dinnerEnd'],
      offersBuffet: json['hasBuffet'] as bool,
      buffetServiceStart: json['buffetStart'],
      buffetServiceEnd: json['buffetEnd'],
      isActive: json['status'] as bool,
      establishmentCategories: (json['restaurantTypes'] as List)
          .map((e) => EstablishmentCategory.fromJson(e))
          .toList(),
      culinaryStyles: (json['cuisines'] as List)
          .map((e) => CulinaryStyle.fromJson(e))
          .toList(),
      businessDays: (json['operatingDays'] as List)
          .map((e) => BusinessDay.fromJson(e))
          .toList(),
      facilities: (json['amenities'] as List)
          .map((e) => Facility.fromJson(e))
          .toList(),
      establishmentImages: (json['images'] as List)
          .map((e) => EstablishmentImage.fromJson(e))
          .toList(),
    );
  }
}

class EstablishmentCategory {
  final int categoryMappingId;
  final int categoryId;
  final String categoryName;
  final String categoryDescription;
  final bool isActive;

  EstablishmentCategory({
    required this.categoryMappingId,
    required this.categoryId,
    required this.categoryName,
    required this.categoryDescription,
    required this.isActive,
  });

  factory EstablishmentCategory.fromJson(Map<String, dynamic> json) {
    return EstablishmentCategory(
      categoryMappingId: json['restaurantTypeMappingId'] as int,
      categoryId: json['restaurantTypeId'] as int,
      categoryName: json['typeName'] as String,
      categoryDescription: json['description'] as String,
      isActive: json['status'] as bool,
    );
  }
}

class CulinaryStyle {
  final int cuisineMappingId;
  final int cuisineId;
  final String cuisineName;
  final String? cuisineDescription;
  final bool isActive;

  CulinaryStyle({
    required this.cuisineMappingId,
    required this.cuisineId,
    required this.cuisineName,
    this.cuisineDescription,
    required this.isActive,
  });

  factory CulinaryStyle.fromJson(Map<String, dynamic> json) {
    return CulinaryStyle(
      cuisineMappingId: json['restaurantCuisineMappingId'] as int,
      cuisineId: json['cuisineId'] as int,
      cuisineName: json['cuisineName'] as String,
      cuisineDescription: json['description'],
      isActive: json['status'] as bool,
    );
  }
}

class BusinessDay {
  final int operatingDayId;
  final int dayId;
  final String dayFullName;
  final String dayShortName;
  final bool isActive;

  BusinessDay({
    required this.operatingDayId,
    required this.dayId,
    required this.dayFullName,
    required this.dayShortName,
    required this.isActive,
  });

  factory BusinessDay.fromJson(Map<String, dynamic> json) {
    return BusinessDay(
      operatingDayId: json['restaurantOperatingDayId'] as int,
      dayId: json['dayId'] as int,
      dayFullName: json['dayName'] as String,
      dayShortName: json['shortName'] as String,
      isActive: json['status'] as bool,
    );
  }
}

class Facility {
  final int facilityMappingId;
  final int facilityId;
  final String facilityName;
  final String? facilityDescription;
  final bool isActive;

  Facility({
    required this.facilityMappingId,
    required this.facilityId,
    required this.facilityName,
    this.facilityDescription,
    required this.isActive,
  });

  factory Facility.fromJson(Map<String, dynamic> json) {
    return Facility(
      facilityMappingId: json['restaurantAmenityMappingId'] as int,
      facilityId: json['amenityId'] as int,
      facilityName: json['amenityName'] as String,
      facilityDescription: json['description'],
      isActive: json['status'] as bool,
    );
  }
}

class EstablishmentImage {
  final int imageMappingId;
  final int imageId;
  final String imageUrl;
  final String imageType;
  final bool isActive;

  EstablishmentImage({
    required this.imageMappingId,
    required this.imageId,
    required this.imageUrl,
    required this.imageType,
    required this.isActive,
  });

  factory EstablishmentImage.fromJson(Map<String, dynamic> json) {
    return EstablishmentImage(
      imageMappingId: json['restaurantImageMappingId'] as int,
      imageId: json['imageId'] as int,
      imageUrl: json['imageUrl'] as String,
      imageType: json['imageType'] as String,
      isActive: json['status'] as bool,
    );
  }
}
