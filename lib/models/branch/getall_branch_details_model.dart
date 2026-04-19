class BranchModel {
  final int branchId;
  final String branchName;
  final String branchCode;
  final String? description;
  final double starRating;
  final String? hotelImageUrl;
  final String countryCode;
  final String telephoneNumber;
  final String email;
  final bool branchIsActive;
  final int organizationId;
  final String organizationName;
  final AddressModel? address;
  final List<BankDetailModel> bankDetails;
  final List<AmenityModel> amenity;
  final List<RoomTypeModel> roomTypes;
  final List<ImageDetailModel> imageDetails;

  BranchModel({
    required this.branchId,
    required this.branchName,
    required this.branchCode,
    this.description,
    required this.starRating,
    this.hotelImageUrl,
    required this.countryCode,
    required this.telephoneNumber,
    required this.email,
    required this.branchIsActive,
    required this.organizationId,
    required this.organizationName,
    this.address,
    required this.bankDetails,
    required this.amenity,
    required this.roomTypes,
    required this.imageDetails,
  });

  factory BranchModel.fromJson(Map<String, dynamic> json) {
    return BranchModel(
      branchId: json['branchId'] ?? 0,
      branchName: json['branchName'] ?? '',
      branchCode: json['branchCode'] ?? '',
      description: json['description'],
      starRating: (json['starRating'] != null)
          ? (json['starRating'] as num).toDouble()
          : 0.0,
      hotelImageUrl: json['hotelImageUrl'],
      countryCode: json['countryCode'] ?? '',
      telephoneNumber: json['telephoneNumber'] ?? '',
      email: json['email'] ?? '',
      branchIsActive: json['branchIsActive'] ?? false,
      organizationId: json['organizationId'] ?? 0,
      organizationName: json['organizationName'] ?? '',
      address: json['address'] != null
          ? AddressModel.fromJson(json['address'])
          : null,
      bankDetails:
          (json['bankDetails'] as List<dynamic>?)
              ?.map((e) => BankDetailModel.fromJson(e))
              .toList() ??
          [],
      amenity:
          (json['amenity'] as List<dynamic>?)
              ?.map((e) => AmenityModel.fromJson(e))
              .toList() ??
          [],
      roomTypes:
          (json['roomTypes'] as List<dynamic>?)
              ?.map((e) => RoomTypeModel.fromJson(e))
              .toList() ??
          [],
      imageDetails:
          (json['imageDetails'] as List<dynamic>?)
              ?.map((e) => ImageDetailModel.fromJson(e))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'branchId': branchId,
      'branchName': branchName,
      'branchCode': branchCode,
      'description': description,
      'starRating': starRating,
      'hotelImageUrl': hotelImageUrl,
      'countryCode': countryCode,
      'telephoneNumber': telephoneNumber,
      'email': email,
      'branchIsActive': branchIsActive,
      'organizationId': organizationId,
      'organizationName': organizationName,
      'address': address?.toJson(),
      'bankDetails': bankDetails.map((e) => e.toJson()).toList(),
      'amenity': amenity.map((e) => e.toJson()).toList(),
      'roomTypes': roomTypes.map((e) => e.toJson()).toList(),
      'imageDetails': imageDetails.map((e) => e.toJson()).toList(),
    };
  }
}

class AddressModel {
  final int addressId;
  final int? countryId;
  final String? countryName;
  final int? stateId;
  final String? stateName;
  final int? cityId;
  final String? cityName;
  final String? addressLine1;
  final String? addressLine2;
  final String? addressLine3;
  final String? latitude;
  final String? longitude;
  final bool? isActive;

  AddressModel({
    required this.addressId,
    this.countryId,
    this.countryName,
    this.stateId,
    this.stateName,
    this.cityId,
    this.cityName,
    this.addressLine1,
    this.addressLine2,
    this.addressLine3,
    this.latitude,
    this.longitude,
    this.isActive,
  });

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      addressId: json['addressId'] ?? 0,
      countryId: json['countryId'],
      countryName: json['countryName'],
      stateId: json['stateId'],
      stateName: json['stateName'],
      cityId: json['cityId'],
      cityName: json['cityName'],
      addressLine1: json['addressLine1'],
      addressLine2: json['addressLine2'],
      addressLine3: json['addressLine3'],
      latitude: json['latitude'],
      longitude: json['longitude'],
      isActive: json['isActive'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'addressId': addressId,
      'countryId': countryId,
      'countryName': countryName,
      'stateId': stateId,
      'stateName': stateName,
      'cityId': cityId,
      'cityName': cityName,
      'addressLine1': addressLine1,
      'addressLine2': addressLine2,
      'addressLine3': addressLine3,
      'latitude': latitude,
      'longitude': longitude,
      'isActive': isActive,
    };
  }
}

class BankDetailModel {
  final int bankDetailId;
  final String? accountHolderName;
  final String? bankName;
  final String? branchName;
  final String? ifscCode;
  final String? accountNumber;
  final String? upiId;
  final bool? isPrimary;

  BankDetailModel({
    required this.bankDetailId,
    this.accountHolderName,
    this.bankName,
    this.branchName,
    this.ifscCode,
    this.accountNumber,
    this.upiId,
    this.isPrimary,
  });

  factory BankDetailModel.fromJson(Map<String, dynamic> json) {
    return BankDetailModel(
      bankDetailId: json['bankDetailId'] ?? 0,
      accountHolderName: json['accountHolderName'],
      bankName: json['bankName'],
      branchName: json['branchName'],
      ifscCode: json['ifscCode'],
      accountNumber: json['accountNumber'],
      upiId: json['upiId'],
      isPrimary: json['isPrimary'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bankDetailId': bankDetailId,
      'accountHolderName': accountHolderName,
      'bankName': bankName,
      'branchName': branchName,
      'ifscCode': ifscCode,
      'accountNumber': accountNumber,
      'upiId': upiId,
      'isPrimary': isPrimary,
    };
  }
}

class AmenityModel {
  final int amenityId;
  final String amenityName;
  final String imagePath;
  final bool amenityStatus;

  AmenityModel({
    required this.amenityId,
    required this.amenityName,
    required this.imagePath,
    required this.amenityStatus,
  });

  factory AmenityModel.fromJson(Map<String, dynamic> json) {
    return AmenityModel(
      amenityId: json['amenityId'] ?? 0,
      amenityName: json['amenityName'] ?? '',
      imagePath: json['imagePath'] ?? '',
      amenityStatus: json['amenityStatus'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'amenityId': amenityId,
      'amenityName': amenityName,
      'imagePath': imagePath,
      'amenityStatus': amenityStatus,
    };
  }
}

class RoomTypeModel {
  final int roomTypeId;
  final String roomTypeName;
  final bool status;

  RoomTypeModel({
    required this.roomTypeId,
    required this.roomTypeName,
    required this.status,
  });

  factory RoomTypeModel.fromJson(Map<String, dynamic> json) {
    return RoomTypeModel(
      roomTypeId: json['roomTypeId'] ?? 0,
      roomTypeName: json['roomTypeName'] ?? '',
      status: json['status'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'roomTypeId': roomTypeId,
      'roomTypeName': roomTypeName,
      'status': status,
    };
  }
}

class ImageDetailModel {
  final int imageId;
  final String images;

  ImageDetailModel({required this.imageId, required this.images});

  factory ImageDetailModel.fromJson(Map<String, dynamic> json) {
    return ImageDetailModel(
      imageId: json['imageId'] ?? 0,
      images: json['images'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'imageId': imageId, 'images': images};
  }
}

//[
//     {
//         "address": {
//             "addressId": 14,
//             "countryId": null,
//             "countryName": "",
//             "stateId": null,
//             "stateName": "",
//             "cityId": null,
//             "cityName": "",
//             "addressLine1": "",
//             "addressLine2": " ",
//             "addressLine3": " ",
//             "latitude": "13.082120",
//             "longitude": "80.274370",
//             "isActive": true
//         },
//         "bankDetails": [
//             {
//                 "bankDetailId": 1009,
//                 "accountHolderName": "",
//                 "bankName": "",
//                 "branchName": "",
//                 "ifscCode": "",
//                 "accountNumber": "",
//                 "upiId": "",
//                 "isPrimary": true
//             }
//         ],
//         "amenity": [],
//         "roomTypes": [],
//         "branchId": 1017,
//         "branchName": "thanjavur",
//         "branchCode": "BR-00015",
//         "description": "",
//         "starRating": 5.0,
//         "hotelImageUrl": null,
//         "countryCode": "91",
//         "telephoneNumber": "919988776655",
//         "email": "Tnj@gmail.com",
//         "branchIsActive": true,
//         "organizationId": 8,
//         "organizationName": "Hotel Harriet",
//         "imageDetails": []
//     },
//     {
//         "address": null,
//         "bankDetails": [
//             {
//                 "bankDetailId": 6,
//                 "accountHolderName": "",
//                 "bankName": "",
//                 "branchName": "",
//                 "ifscCode": "",
//                 "accountNumber": "",
//                 "upiId": "",
//                 "isPrimary": true
//             }
//         ],
//         "amenity": [
//             {
//                 "amenityId": 8,
//                 "amenityName": "wifi",
//                 "imagePath": "AmenityImage/wi-fi-icon_20250826_162803281.png",
//                 "amenityStatus": false
//             }
//         ],
//         "roomTypes": [],
//         "branchId": 12,
//         "branchName": "test123",
//         "branchCode": "BR-00012",
//         "description": "sadasdas",
//         "starRating": 1.5,
//         "hotelImageUrl": null,
//         "countryCode": "91",
//         "telephoneNumber": "912423423423",
//         "email": "tdasdest@gmail.com",
//         "branchIsActive": true,
//         "organizationId": 8,
//         "organizationName": "Hotel Harriet",
//         "imageDetails": []
//     },
//     {
//         "address": null,
//         "bankDetails": [
//             {
//                 "bankDetailId": 7,
//                 "accountHolderName": "",
//                 "bankName": "",
//                 "branchName": "",
//                 "ifscCode": "",
//                 "accountNumber": "",
//                 "upiId": "",
//                 "isPrimary": true
//             }
//         ],
//         "amenity": [],
//         "roomTypes": [],
//         "branchId": 13,
//         "branchName": "madurai",
//         "branchCode": "BR-00013",
//         "description": "",
//         "starRating": 5.0,
//         "hotelImageUrl": null,
//         "countryCode": "91",
//         "telephoneNumber": "919988776655",
//         "email": "madurai@gmail.com",
//         "branchIsActive": true,
//         "organizationId": 8,
//         "organizationName": "Hotel Harriet",
//         "imageDetails": []
//     },
//     {
//         "address": null,
//         "bankDetails": [
//             {
//                 "bankDetailId": 8,
//                 "accountHolderName": "",
//                 "bankName": "",
//                 "branchName": "",
//                 "ifscCode": "",
//                 "accountNumber": "",
//                 "upiId": "",
//                 "isPrimary": true
//             }
//         ],
//         "amenity": [],
//         "roomTypes": [],
//         "branchId": 14,
//         "branchName": "chennai",
//         "branchCode": "BR-00014",
//         "description": "",
//         "starRating": 5.0,
//         "hotelImageUrl": null,
//         "countryCode": "91",
//         "telephoneNumber": "919988776655",
//         "email": "chennai@gmail.com",
//         "branchIsActive": true,
//         "organizationId": 8,
//         "organizationName": "Hotel Harriet",
//         "imageDetails": []
//     },
//     {
//         "address": {
//             "addressId": 9,
//             "countryId": 1,
//             "countryName": "India",
//             "stateId": 1,
//             "stateName": "Tamilnadu",
//             "cityId": 1,
//             "cityName": "Chennai",
//             "addressLine1": "mela street melamaravakkadu",
//             "addressLine2": "Mannargudi",
//             "addressLine3": "",
//             "latitude": "10.663510",
//             "longitude": "79.444867",
//             "isActive": true
//         },
//         "bankDetails": [
//             {
//                 "bankDetailId": 1,
//                 "accountHolderName": "",
//                 "bankName": "",
//                 "branchName": "",
//                 "ifscCode": "",
//                 "accountNumber": "",
//                 "upiId": "",
//                 "isPrimary": true
//             }
//         ],
//         "amenity": [],
//         "roomTypes": [],
//         "branchId": 2,
//         "branchName": "Continental Newyork",
//         "branchCode": "BR-00002",
//         "description": "",
//         "starRating": 5.0,
//         "hotelImageUrl": null,
//         "countryCode": "IN",
//         "telephoneNumber": "919361457950",
//         "email": "continentalnewyork@gmail.com",
//         "branchIsActive": true,
//         "organizationId": 1,
//         "organizationName": "Continental",
//         "imageDetails": [
//             {
//                 "imageId": 2,
//                 "images": "BranchImages/ironing_20250826_121227134.png"
//             },
//             {
//                 "imageId": 3,
//                 "images": "BranchImages/wi-fi-icon - Copy_20250826_121409450.png"
//             },
//             {
//                 "imageId": 4,
//                 "images": "BranchImages/wi-fi-icon_20250826_121409467.png"
//             },
//             {
//                 "imageId": 5,
//                 "images": "BranchImages/smart-tv_20250826_121409477.png"
//             }
//         ]
//     },
//     {
//         "address": null,
//         "bankDetails": [
//             {
//                 "bankDetailId": 5,
//                 "accountHolderName": "",
//                 "bankName": "",
//                 "branchName": "",
//                 "ifscCode": "",
//                 "accountNumber": "",
//                 "upiId": "",
//                 "isPrimary": true
//             }
//         ],
//         "amenity": [],
//         "roomTypes": [],
//         "branchId": 11,
//         "branchName": "harriet chennaiasdasdasda",
//         "branchCode": "BR-00011",
//         "description": "",
//         "starRating": 4.5,
//         "hotelImageUrl": null,
//         "countryCode": "91",
//         "telephoneNumber": "919658435221",
//         "email": "tesdasdast@gmail.com",
//         "branchIsActive": true,
//         "organizationId": 1,
//         "organizationName": "Continental",
//         "imageDetails": []
//     },
//     {
//         "address": null,
//         "bankDetails": [
//             {
//                 "bankDetailId": 4,
//                 "accountHolderName": "",
//                 "bankName": "",
//                 "branchName": "",
//                 "ifscCode": "",
//                 "accountNumber": "",
//                 "upiId": "",
//                 "isPrimary": true
//             }
//         ],
//         "amenity": [],
//         "roomTypes": [],
//         "branchId": 10,
//         "branchName": "Continental Newyorkss",
//         "branchCode": "BR-00010",
//         "description": "",
//         "starRating": 1.0,
//         "hotelImageUrl": null,
//         "countryCode": "91",
//         "telephoneNumber": "919768572234",
//         "email": "testas@gmail.com",
//         "branchIsActive": true,
//         "organizationId": 1,
//         "organizationName": "Continental",
//         "imageDetails": []
//     },
//     {
//         "address": {
//             "addressId": 7,
//             "countryId": 1,
//             "countryName": "India",
//             "stateId": 1,
//             "stateName": "Tamilnadu",
//             "cityId": 1,
//             "cityName": "Chennai",
//             "addressLine1": "test",
//             "addressLine2": "",
//             "addressLine3": "",
//             "latitude": "",
//             "longitude": "",
//             "isActive": true
//         },
//         "bankDetails": [
//             {
//                 "bankDetailId": 3,
//                 "accountHolderName": "Ahathian",
//                 "bankName": "test",
//                 "branchName": "trst",
//                 "ifscCode": "",
//                 "accountNumber": "",
//                 "upiId": "",
//                 "isPrimary": true
//             }
//         ],
//         "amenity": [],
//         "roomTypes": [],
//         "branchId": 9,
//         "branchName": "chennai twooo",
//         "branchCode": "BR-00009",
//         "description": "madras",
//         "starRating": 5.0,
//         "hotelImageUrl": null,
//         "countryCode": "IN",
//         "telephoneNumber": "987654321",
//         "email": "chennaitoadrass@gmail.com",
//         "branchIsActive": true,
//         "organizationId": 1,
//         "organizationName": "Continental",
//         "imageDetails": []
//     },
//     {
//         "address": {
//             "addressId": 2,
//             "countryId": 1,
//             "countryName": "India",
//             "stateId": 1,
//             "stateName": "Tamilnadu",
//             "cityId": 1,
//             "cityName": "Chennai",
//             "addressLine1": "chennai",
//             "addressLine2": "chennai",
//             "addressLine3": "test",
//             "latitude": "127836",
//             "longitude": "128937",
//             "isActive": true
//         },
//         "bankDetails": [],
//         "amenity": [],
//         "roomTypes": [],
//         "branchId": 8,
//         "branchName": "chennai",
//         "branchCode": "BR-00008",
//         "description": "test",
//         "starRating": 5.0,
//         "hotelImageUrl": null,
//         "countryCode": "91",
//         "telephoneNumber": "9876543210",
//         "email": "chennai@gmail.com",
//         "branchIsActive": true,
//         "organizationId": 1,
//         "organizationName": "Continental",
//         "imageDetails": []
//     },
//     {
//         "address": null,
//         "bankDetails": [
//             {
//                 "bankDetailId": 2,
//                 "accountHolderName": "",
//                 "bankName": "",
//                 "branchName": "",
//                 "ifscCode": "",
//                 "accountNumber": "",
//                 "upiId": "",
//                 "isPrimary": true
//             }
//         ],
//         "amenity": [],
//         "roomTypes": [],
//         "branchId": 7,
//         "branchName": "Continental mannargudi",
//         "branchCode": "BR-00007",
//         "description": "",
//         "starRating": 3.5,
//         "hotelImageUrl": null,
//         "countryCode": "91",
//         "telephoneNumber": "919876543211",
//         "email": "sjahathian@gmail.com",
//         "branchIsActive": true,
//         "organizationId": 1,
//         "organizationName": "Continental",
//         "imageDetails": []
//     },
//     {
//         "address": null,
//         "bankDetails": [],
//         "amenity": [],
//         "roomTypes": [],
//         "branchId": 6,
//         "branchName": "Trichy",
//         "branchCode": "BR-00006",
//         "description": "dyerrs",
//         "starRating": 4.0,
//         "hotelImageUrl": null,
//         "countryCode": "91",
//         "telephoneNumber": "917979865545",
//         "email": "arunamanamadurai@gmail.com",
//         "branchIsActive": true,
//         "organizationId": 9,
//         "organizationName": "the Park",
//         "imageDetails": []
//     },
//     {
//         "address": null,
//         "bankDetails": [],
//         "amenity": [
//             {
//                 "amenityId": 8,
//                 "amenityName": "wifi",
//                 "imagePath": "AmenityImage/wi-fi-icon_20250826_162803281.png",
//                 "amenityStatus": false
//             }
//         ],
//         "roomTypes": [
//             {
//                 "roomTypeId": 4,
//                 "roomTypeName": "ac",
//                 "status": true
//             }
//         ],
//         "branchId": 5,
//         "branchName": "Rameshwaram Hotel",
//         "branchCode": "BR-00005",
//         "description": "",
//         "starRating": 4.5,
//         "hotelImageUrl": null,
//         "countryCode": "91",
//         "telephoneNumber": "918654791230",
//         "email": "info@hotelharriet.com",
//         "branchIsActive": true,
//         "organizationId": 8,
//         "organizationName": "Hotel Harriet",
//         "imageDetails": []
//     },
//     {
//         "address": null,
//         "bankDetails": [],
//         "amenity": [],
//         "roomTypes": [
//             {
//                 "roomTypeId": 8,
//                 "roomTypeName": "Normal",
//                 "status": true
//             }
//         ],
//         "branchId": 4,
//         "branchName": "Madurai",
//         "branchCode": "BR-00004",
//         "description": "",
//         "starRating": 4.0,
//         "hotelImageUrl": null,
//         "countryCode": "91",
//         "telephoneNumber": "915457873055",
//         "email": "admin@example.com",
//         "branchIsActive": true,
//         "organizationId": 1,
//         "organizationName": "Continental",
//         "imageDetails": []
//     },
//     {
//         "address": null,
//         "bankDetails": [],
//         "amenity": [],
//         "roomTypes": [],
//         "branchId": 3,
//         "branchName": "Rameshwaram",
//         "branchCode": "BR-00003",
//         "description": "",
//         "starRating": 4.0,
//         "hotelImageUrl": null,
//         "countryCode": "91",
//         "telephoneNumber": "917889465321",
//         "email": "hotelharriet@gmail.com",
//         "branchIsActive": true,
//         "organizationId": 8,
//         "organizationName": "Hotel Harriet",
//         "imageDetails": []
//     },
//     {
//         "address": null,
//         "bankDetails": [],
//         "amenity": [],
//         "roomTypes": [
//             {
//                 "roomTypeId": 1,
//                 "roomTypeName": "Standard Room",
//                 "status": true
//             },
//             {
//                 "roomTypeId": 3,
//                 "roomTypeName": "Superior Room",
//                 "status": true
//             },
//             {
//                 "roomTypeId": 5,
//                 "roomTypeName": "Deluxe Economic ",
//                 "status": true
//             },
//             {
//                 "roomTypeId": 6,
//                 "roomTypeName": "luxury Room",
//                 "status": true
//             },
//             {
//                 "roomTypeId": 7,
//                 "roomTypeName": "luxury Roomss",
//                 "status": true
//             }
//         ],
//         "branchId": 1,
//         "branchName": "Continental Chennai",
//         "branchCode": "BR-00001",
//         "description": "test",
//         "starRating": 4.0,
//         "hotelImageUrl": null,
//         "countryCode": "+91",
//         "telephoneNumber": "986543211",
//         "email": "asdfgh@gmailc.om",
//         "branchIsActive": true,
//         "organizationId": 1,
//         "organizationName": "Continental",
//         "imageDetails": []
//     }
// ]
