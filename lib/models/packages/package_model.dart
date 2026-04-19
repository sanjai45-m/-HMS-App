// payroll/package/package_model.dart

import '../../core/utils/constant.dart';
import '../../widgets/addreservation/packages_card.dart';

class PackageResponse {
  final List<PackageModel> packages;
  final PackagePagination pagination;

  PackageResponse({required this.packages,  required this.pagination,});

  factory PackageResponse.fromJson(Map<String, dynamic> json) {
    var packagesList = json['packages'] as List;
    List<PackageModel> package = packagesList
        .map((packageJson) => PackageModel.fromJson(packageJson))
        .toList();

    return PackageResponse(packages: package,
      pagination: PackagePagination.fromJson(json['pagination']),);
  }
}

class PackageModel {
  final int packageId;
  final String packageName;
  final int branchId;
  final String branchName;
  final int packageCategoryId;
  final String packageCategoryName;
  final int numberOfDays;
  final int maximumNoOfPerson;
  final String quickItinerary;
  final double packagePricePerPerson;
  final bool status;
  final List<Inclusion> inclusions;
  final List<Exclusion> exclusions;
  final List<PackageImage> images;
  final List<PackageTax> taxes;
  final List<PackageDiscount> discounts;
  final double taxAmount;
  final double totalAmountWithTax;
  final List<Itinerary> itinerary;

  PackageModel({
    required this.packageId,
    required this.packageName,
    required this.branchId,
    required this.branchName,
    required this.packageCategoryId,
    required this.packageCategoryName,
    required this.numberOfDays,
    required this.maximumNoOfPerson,
    required this.quickItinerary,
    required this.packagePricePerPerson,
    required this.status,
    required this.inclusions,
    required this.exclusions,
    required this.images,
    required this.taxes,
    required this.discounts,
    required this.taxAmount,
    required this.totalAmountWithTax,
    required this.itinerary,
  });

  factory PackageModel.fromJson(Map<String, dynamic> json) {
    return PackageModel(
      packageId: json['packageId'] ?? 0,
      packageName: json['packageName'] ?? '',
      branchId: json['branchId'] ?? 0,
      branchName: json['branchName'] ?? '',
      packageCategoryId: json['packageCategoryId'] ?? 0,
      packageCategoryName: json['packageCategoryName'] ?? '',
      numberOfDays: json['numberOfDays'] ?? 0,
      maximumNoOfPerson: json['maximumNoOfPerson'] ?? 0,
      quickItinerary: json['quickItinerary'] ?? '',
      packagePricePerPerson: (json['packagePricePerPerson'] ?? 0.0).toDouble(),
      status: json['status'] ?? false,
      inclusions:
      (json['inclusions'] as List<dynamic>?)
          ?.map((item) => Inclusion.fromJson(item))
          .toList() ??
          [],
      exclusions:
      (json['exclusions'] as List<dynamic>?)
          ?.map((item) => Exclusion.fromJson(item))
          .toList() ??
          [],
      images:
      (json['images'] as List<dynamic>?)
          ?.map((item) => PackageImage.fromJson(item))
          .toList() ??
          [],
      taxes:
      (json['taxes'] as List<dynamic>?)
          ?.map((item) => PackageTax.fromJson(item))
          .toList() ??
          [],
      discounts:
      (json['discounts'] as List<dynamic>?)
          ?.map((item) => PackageDiscount.fromJson(item))
          .toList() ??
          [],
      taxAmount: (json['taxAmount'] ?? 0.0).toDouble(),
      totalAmountWithTax: (json['totalAmountWithTax'] ?? 0.0).toDouble(),
      itinerary:
      (json['itinerary'] as List<dynamic>?)
          ?.map((item) => Itinerary.fromJson(item))
          .toList() ??
          [],
    );
  }

  Package toUIPackage() {
    return Package(
      days: "$numberOfDays DAYS",
      title: packageName,
      description: quickItinerary,
      price: "₹${packagePricePerPerson.toStringAsFixed(2)}",
      image: images.isNotEmpty
          ? "${BaseUrl.imageUrl}/${images.first.imagePath}"
          : "https://picsum.photos/200/200", // fallback image
      packageModel: this,
    );
  }
}

class Inclusion {
  final int inclusionsId;
  final String inclusionstext;

  Inclusion({required this.inclusionsId, required this.inclusionstext});

  factory Inclusion.fromJson(Map<String, dynamic> json) {
    return Inclusion(
      inclusionsId: json['inclusionsId'] ?? 0,
      inclusionstext: json['inclusionstext'] ?? '',
    );
  }
}

class Exclusion {
  final int exclusionId;
  final String exclusiontext;

  Exclusion({required this.exclusionId, required this.exclusiontext});

  factory Exclusion.fromJson(Map<String, dynamic> json) {
    return Exclusion(
      exclusionId: json['exclusionId'] ?? 0,
      exclusiontext: json['exclusiontext'] ?? '',
    );
  }
}

class PackageImage {
  final int imageId;
  final String imagePath;

  PackageImage({required this.imageId, required this.imagePath});

  factory PackageImage.fromJson(Map<String, dynamic> json) {
    return PackageImage(
      imageId: json['imageId'] ?? 0,
      imagePath: json['imagePath'] ?? '',
    );
  }
}

class PackageTax {
  final int taxId;
  final double taxPercentage;
  final String taxName;

  PackageTax({required this.taxId, required this.taxPercentage , required this.taxName});

  factory PackageTax.fromJson(Map<String, dynamic> json) {
    return PackageTax(
      taxId: json['taxId'] ?? 0,
      taxPercentage: (json['taxPercentage'] ?? 0.0).toDouble(),
      taxName: json['taxName'] ?? '',
    );
  }
}

class PackageDiscount {
  final int packageId;
  final double discountPercentage;
  final double discountedPrice;
  final double discountAmount;

  PackageDiscount({
    required this.packageId,
    required this.discountPercentage,
    required this.discountedPrice,
    required this.discountAmount,
  });

  factory PackageDiscount.fromJson(Map<String, dynamic> json) {
    return PackageDiscount(
      packageId: json['packageId'] ?? 0,
      discountPercentage: (json['discountPercentage'] ?? 0.0).toDouble(),
      discountedPrice: (json['discountedPrice'] ?? 0.0).toDouble(),
      discountAmount: (json['discountAmount'] ?? 0.0).toDouble(),
    );
  }
}

class Itinerary {
  final int id;
  final int packageId;
  final int day;
  final String dayHeading;
  final String dayDescription;
  final String itineraryImagePath;

  Itinerary({
    required this.id,
    required this.packageId,
    required this.day,
    required this.dayHeading,
    required this.dayDescription,
    required this.itineraryImagePath,
  });

  factory Itinerary.fromJson(Map<String, dynamic> json) {
    return Itinerary(
      id: json['id'] ?? 0,
      packageId: json['packageId'] ?? 0,
      day: json['day'] ?? 0,
      dayHeading: json['dayHeading'] ?? '',
      dayDescription: json['dayDescription'] ?? '',
      itineraryImagePath: json['itineraryImagePath'] ?? '',
    );
  }
}

class PackagePagination {
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  PackagePagination({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory PackagePagination.fromJson(Map<String, dynamic> json) {
    return PackagePagination(
      total: json['total'] ?? 0,
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 20,
      totalPages: json['totalPages'] ?? 1,
    );
  }
}
