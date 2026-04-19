class RestaurantApiResponse {
  List<Restaurants>? restaurants;
  PaginationResponse? paginationResponse;

  RestaurantApiResponse({this.restaurants, this.paginationResponse});

  RestaurantApiResponse.fromJson(Map<String, dynamic> json) {
    if (json['restaurants'] != null) {
      restaurants = <Restaurants>[];
      json['restaurants'].forEach((v) {
        restaurants!.add(Restaurants.fromJson(v));
      });
    }
    paginationResponse = json['paginationResponse'] != null
        ? PaginationResponse.fromJson(json['paginationResponse'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (restaurants != null) {
      data['restaurants'] = restaurants!.map((v) => v.toJson()).toList();
    }
    if (paginationResponse != null) {
      data['paginationResponse'] = paginationResponse!.toJson();
    }
    return data;
  }
}

class Restaurants {
  int? restaurantId;
  int? branchId;
  String? branchName;
  String? restaurantName;
  String? mobileNumber;
  String? email;
  String? description;
  bool? hasRoomService;
  String? openingTime;
  String? closingTime;
  String? breakfastStart;
  String? breakfastEnd;
  String? lunchStart;
  String? lunchEnd;
  String? dinnerStart;
  String? dinnerEnd;
  bool? hasBuffet;
  String? buffetStart;
  String? buffetEnd;
  bool? status;
  String? createdon;
  String? updatedon;
  List<RestaurantTypes>? restaurantTypes;
  List<Cuisines>? cuisines;
  List<OperatingDays>? operatingDays;
  List<dynamic>? amenities;
  List<dynamic>? images;

  Restaurants({
    this.restaurantId,
    this.branchId,
    this.branchName,
    this.restaurantName,
    this.mobileNumber,
    this.email,
    this.description,
    this.hasRoomService,
    this.openingTime,
    this.closingTime,
    this.breakfastStart,
    this.breakfastEnd,
    this.lunchStart,
    this.lunchEnd,
    this.dinnerStart,
    this.dinnerEnd,
    this.hasBuffet,
    this.buffetStart,
    this.buffetEnd,
    this.status,
    this.restaurantTypes,
    this.cuisines,
    this.operatingDays,
    this.amenities,
    this.images,
    this.createdon,
    this.updatedon
  });

  Restaurants.fromJson(Map<String, dynamic> json) {
    restaurantId = json['restaurantId'];
    branchId = json['branchId'];
    branchName = json['branchName'];
    restaurantName = json['restaurantName'];
    mobileNumber = json['mobileNumber'];
    email = json['email'];
    description = json['description'];
    hasRoomService = json['hasRoomService'];
    openingTime = json['openingTime'];
    closingTime = json['closingTime'];
    breakfastStart = json['breakfastStart'];
    breakfastEnd = json['breakfastEnd'];
    lunchStart = json['lunchStart'];
    lunchEnd = json['lunchEnd'];
    dinnerStart = json['dinnerStart'];
    dinnerEnd = json['dinnerEnd'];
    hasBuffet = json['hasBuffet'];
    buffetStart = json['buffetStart'];
    buffetEnd = json['buffetEnd'];
    status = json['status'];
    createdon = json['createdDate'];
    updatedon = json['updatedDate'];
    if (json['restaurantTypes'] != null) {
      restaurantTypes = <RestaurantTypes>[];
      json['restaurantTypes'].forEach((v) {
        restaurantTypes!.add(RestaurantTypes.fromJson(v));
      });
    }
    if (json['cuisines'] != null) {
      cuisines = <Cuisines>[];
      json['cuisines'].forEach((v) {
        cuisines!.add(Cuisines.fromJson(v));
      });
    }
    if (json['operatingDays'] != null) {
      operatingDays = <OperatingDays>[];
      json['operatingDays'].forEach((v) {
        operatingDays!.add(OperatingDays.fromJson(v));
      });
    }
    if (json['amenities'] != null) {
      amenities = <dynamic>[];
      json['amenities'].forEach((v) {
        amenities!.add(v);
      });
    }
    if (json['images'] != null) {
      images = <dynamic>[];
      json['images'].forEach((v) {
        images!.add(v);
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['restaurantId'] = restaurantId;
    data['branchId'] = branchId;
    data['branchName'] = branchName;
    data['restaurantName'] = restaurantName;
    data['mobileNumber'] = mobileNumber;
    data['email'] = email;
    data['description'] = description;
    data['hasRoomService'] = hasRoomService;
    data['openingTime'] = openingTime;
    data['closingTime'] = closingTime;
    data['breakfastStart'] = breakfastStart;
    data['breakfastEnd'] = breakfastEnd;
    data['lunchStart'] = lunchStart;
    data['lunchEnd'] = lunchEnd;
    data['dinnerStart'] = dinnerStart;
    data['dinnerEnd'] = dinnerEnd;
    data['hasBuffet'] = hasBuffet;
    data['buffetStart'] = buffetStart;
    data['buffetEnd'] = buffetEnd;
    data['status'] = status;
    data['createdDate'] = createdon;
    data['updatedDate'] = updatedon;
    if (restaurantTypes != null) {
      data['restaurantTypes'] = restaurantTypes!
          .map((v) => v.toJson())
          .toList();
    }
    if (cuisines != null) {
      data['cuisines'] = cuisines!.map((v) => v.toJson()).toList();
    }
    if (operatingDays != null) {
      data['operatingDays'] = operatingDays!.map((v) => v.toJson()).toList();
    }
    if (amenities != null) {
      data['amenities'] = amenities!.map((v) => v).toList();
    }
    if (images != null) {
      data['images'] = images!.map((v) => v).toList();
    }
    return data;
  }
}

class RestaurantTypes {
  int? restaurantTypeMappingId;
  int? restaurantTypeId;
  String? typeName;
  String? description;
  bool? status;

  RestaurantTypes({
    this.restaurantTypeMappingId,
    this.restaurantTypeId,
    this.typeName,
    this.description,
    this.status,
  });

  RestaurantTypes.fromJson(Map<String, dynamic> json) {
    restaurantTypeMappingId = json['restaurantTypeMappingId'];
    restaurantTypeId = json['restaurantTypeId'];
    typeName = json['typeName'];
    description = json['description'];
    status = json['status'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['restaurantTypeMappingId'] = restaurantTypeMappingId;
    data['restaurantTypeId'] = restaurantTypeId;
    data['typeName'] = typeName;
    data['description'] = description;
    data['status'] = status;
    return data;
  }
}

class Cuisines {
  int? restaurantCuisineMappingId;
  int? cuisineId;
  String? cuisineName;
  String? description;
  bool? status;

  Cuisines({
    this.restaurantCuisineMappingId,
    this.cuisineId,
    this.cuisineName,
    this.description,
    this.status,
  });

  Cuisines.fromJson(Map<String, dynamic> json) {
    restaurantCuisineMappingId = json['restaurantCuisineMappingId'];
    cuisineId = json['cuisineId'];
    cuisineName = json['cuisineName'];
    description = json['description'];
    status = json['status'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['restaurantCuisineMappingId'] = restaurantCuisineMappingId;
    data['cuisineId'] = cuisineId;
    data['cuisineName'] = cuisineName;
    data['description'] = description;
    data['status'] = status;
    return data;
  }
}

class OperatingDays {
  int? restaurantOperatingDayId;
  int? dayId;
  String? dayName;
  String? operationalStartTime;
  String? operationalEndTime;
  String? shortName;
  bool? status;

  OperatingDays({
    this.restaurantOperatingDayId,
    this.dayId,
    this.dayName,
    this.operationalStartTime,
    this.operationalEndTime,
    this.shortName,
    this.status,
  });

  OperatingDays.fromJson(Map<String, dynamic> json) {
    restaurantOperatingDayId = json['restaurantOperatingDayId'];
    dayId = json['dayId'];
    dayName = json['dayName'];
    operationalStartTime = json['operationalStartTime'];
    operationalEndTime = json['operationalEndTime'];
    shortName = json['shortName'];
    status = json['status'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['restaurantOperatingDayId'] = restaurantOperatingDayId;
    data['dayId'] = dayId;
    data['dayName'] = dayName;
    data['operationalStartTime'] = operationalStartTime;
    data['operationalEndTime'] = operationalEndTime;
    data['shortName'] = shortName;
    data['status'] = status;
    return data;
  }
}

class PaginationResponse {
  int? total;
  int? page;
  int? limit;
  int? totalPages;

  PaginationResponse({this.total, this.page, this.limit, this.totalPages});

  PaginationResponse.fromJson(Map<String, dynamic> json) {
    total = json['total'];
    page = json['page'];
    limit = json['limit'];
    totalPages = json['totalPages'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['total'] = total;
    data['page'] = page;
    data['limit'] = limit;
    data['totalPages'] = totalPages;
    return data;
  }
}
