// payroll/package/package_response_model.dart
import '../../core/utils/constant.dart';

class PackageListResponse {
  final PackageData data;

  PackageListResponse({required this.data});

  factory PackageListResponse.fromJson(Map<String, dynamic> json) {
    return PackageListResponse(data: PackageData.fromJson(json['data']));
  }
}

class PackageData {
  final List<PackageModel> packages;
  final Pagination pagination;

  PackageData({required this.packages, required this.pagination});

  factory PackageData.fromJson(Map<String, dynamic> json) {
    return PackageData(
      packages: (json['packages'] as List)
          .map((item) => PackageModel.fromJson(item))
          .toList(),
      pagination: Pagination.fromJson(json['pagination']),
    );
  }
}

class Pagination {
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  Pagination({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) {
    return Pagination(
      total: json['total'],
      page: json['page'],
      limit: json['limit'],
      totalPages: json['totalPages'],
    );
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
  final String createdDate;
  final String updatedDate;
  final List<Inclusion> inclusions;
  final List<Exclusion> exclusions;
  final List<PackageImage> images;
  final List<Tax> taxes;
  final List<PackageDiscount>
  discounts; // Updated from List<dynamic> to List<PackageDiscount>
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
    required this.createdDate,
    required this.updatedDate,
    required this.inclusions,
    required this.exclusions,
    required this.images,
    required this.taxes,
    required this.discounts,
    required this.taxAmount,
    required this.totalAmountWithTax,
    required this.itinerary,
  });

  // Helper getters to match your existing UI
  String get id => packageId.toString();
  String get name => packageName;
  String get subtitle => packageCategoryName;
  double get price => packagePricePerPerson;

  // Get the current discount percentage from discounts array
  double get discountPercent =>
      discounts.isNotEmpty ? discounts.first.discountPercentage : 0.0;

  // Get discounted price from discounts array or calculate it
  double get discountPrice => discounts.isNotEmpty
      ? discounts.first.discountedPrice
      : packagePricePerPerson;

  // Get discount amount
  double get discountAmount =>
      discounts.isNotEmpty ? discounts.first.discountAmount : 0.0;

  String get duration => '$numberOfDays Days';
  String get statusText => status ? 'Active' : 'Inactive';
  String get date => _formatDate(createdDate);
  String? get image => images.isNotEmpty ? images.first.imagePath : null;

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return '${date.day} ${_getMonthName(date.month)} ${date.year}';
    } catch (e) {
      return dateString;
    }
  }

  String _getMonthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month - 1];
  }

  factory PackageModel.fromJson(Map<String, dynamic> json) {
    return PackageModel(
      packageId: json['packageId'],
      packageName: json['packageName'] ?? '',
      branchId: json['branchId'],
      branchName: json['branchName'] ?? '',
      packageCategoryId: json['packageCategoryId'],
      packageCategoryName: json['packageCategoryName'] ?? '',
      numberOfDays: json['numberOfDays'],
      maximumNoOfPerson: json['maximumNoOfPerson'],
      quickItinerary: json['quickItinerary'] ?? '',
      packagePricePerPerson: (json['packagePricePerPerson'] as num).toDouble(),
      status: json['status'],
      createdDate: json['createdDate'] ?? '',
      updatedDate: json['updatedDate'] ?? '',
      inclusions: (json['inclusions'] as List)
          .map((item) => Inclusion.fromJson(item))
          .toList(),
      exclusions: (json['exclusions'] as List)
          .map((item) => Exclusion.fromJson(item))
          .toList(),
      images: (json['images'] as List)
          .map((item) => PackageImage.fromJson(item))
          .toList(),
      taxes: (json['taxes'] as List).map((item) => Tax.fromJson(item)).toList(),
      discounts: (json['discounts'] as List)
          .map((item) => PackageDiscount.fromJson(item))
          .toList(),
      taxAmount: (json['taxAmount'] as num).toDouble(),
      totalAmountWithTax: (json['totalAmountWithTax'] as num).toDouble(),
      itinerary: (json['itinerary'] as List)
          .map((item) => Itinerary.fromJson(item))
          .toList(),
    );
  }
}

// New PackageDiscount class to handle discount data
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
      packageId: json['packageId'],
      discountPercentage: (json['discountPercentage'] as num).toDouble(),
      discountedPrice: (json['discountedPrice'] as num).toDouble(),
      discountAmount: (json['discountAmount'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'packageId': packageId,
      'discountPercentage': discountPercentage,
      'discountedPrice': discountedPrice,
      'discountAmount': discountAmount,
    };
  }
}

class Inclusion {
  final int inclusionsId;
  final String inclusionstext;

  Inclusion({required this.inclusionsId, required this.inclusionstext});

  factory Inclusion.fromJson(Map<String, dynamic> json) {
    return Inclusion(
      inclusionsId: json['inclusionsId'],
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
      exclusionId: json['exclusionId'],
      exclusiontext: json['exclusiontext'] ?? '',
    );
  }
}

class PackageImage {
  final int imageId;
  final String imagePath;

  PackageImage({required this.imageId, required this.imagePath});
  String get fullImageUrl => "${BaseUrl.imageUrl}$imagePath";

  factory PackageImage.fromJson(Map<String, dynamic> json) {
    return PackageImage(
      imageId: json['imageId'],
      imagePath: json['imagePath'] ?? '',
    );
  }
}

class Tax {
  final int taxId;
  final String taxName;
  final double taxPercentage;
  final double taxAmount;

  Tax({
    required this.taxId,
    required this.taxName,
    required this.taxPercentage,
    required this.taxAmount,
  });

  factory Tax.fromJson(Map<String, dynamic> json) {
    return Tax(
      taxId: json['taxId'],
      taxName: json['taxName'] ?? '',
      taxPercentage: (json['taxPercentage'] as num).toDouble(),
      taxAmount: (json['taxAmount'] as num).toDouble(),
    );
  }
}

class Itinerary {
  final int id;
  final int packageId;
  final int day;
  final String? dayHeading;
  final String? dayDescription;
  final String? itineraryImagePath;

  Itinerary({
    required this.id,
    required this.packageId,
    required this.day,
    this.dayHeading,
    this.dayDescription,
    this.itineraryImagePath,
  });

  factory Itinerary.fromJson(Map<String, dynamic> json) {
    return Itinerary(
      id: json['id'],
      packageId: json['packageId'],
      day: json['day'],
      dayHeading: json['dayHeading'],
      dayDescription: json['dayDescription'],
      itineraryImagePath: json['itineraryImagePath'],
    );
  }
}
