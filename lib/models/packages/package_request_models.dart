// Models for the JSON structure of Inclusions and Exclusions

// Update InclusionModel to include a flag for deletion
class InclusionModel {
  int? inclusionsId;
  String inclusionsText;
  bool? isDeleted; // Add this flag

  InclusionModel({
    this.inclusionsId,
    required this.inclusionsText,
    this.isDeleted = false,
  });

  // Add toJson method if not present
  Map<String, dynamic> toJson() => {
    'inclusionsId': inclusionsId,
    'inclusionsText': inclusionsText,
    'isDeleted': isDeleted,
  };
}

// Update ExclusionModel similarly
class ExclusionModel {
  int? exclusionId;
  String exclusionText;
  bool? isDeleted; // Add this flag

  ExclusionModel({
    this.exclusionId,
    required this.exclusionText,
    this.isDeleted = false,
  });

  Map<String, dynamic> toJson() => {
    'exclusionId': exclusionId,
    'exclusionText': exclusionText,
    'isDeleted': isDeleted,
  };
}

class PackageCreationData {
  final int branchId;
  final int packageCategoryId;
  final String packageName;
  final int numberOfDays;
  final int maximumNoOfPerson;
  final String quickItinerary;
  final double packagePricePerPerson;
  final String taxJson; // JSON string of selected Tax IDs, e.g., "[1, 2]"
  // PackageImage is handled as File list separately for form-data
  final List<InclusionModel> inclusions;
  final List<ExclusionModel> exclusions;
  final String? packageDescription; // Added based on controller map

  PackageCreationData({
    required this.branchId,
    required this.packageCategoryId,
    required this.packageName,
    required this.numberOfDays,
    required this.maximumNoOfPerson,
    required this.quickItinerary,
    required this.packagePricePerPerson,
    required this.taxJson,
    required this.inclusions,
    required this.exclusions,
    this.packageDescription,
  });

  Map<String, dynamic> toJson() {
    return {
      'BranchId': branchId,
      'PackageCategoryId': packageCategoryId,
      'PackageName': packageName,
      'NumberOfDays': numberOfDays,
      'MaximumNoOfPerson': maximumNoOfPerson,
      'QuickItinerary': quickItinerary,
      'PackagePricePerPerson': packagePricePerPerson,
      'TaxJson': taxJson,
      'InclusionJson': inclusions
          .map((i) => i.toJson())
          .toList(), // Convert list of objects to list of maps
      'ExclusionJson': exclusions
          .map((e) => e.toJson())
          .toList(), // Convert list of objects to list of maps
      'PackageDescription': packageDescription,
    };
  }
}

class PackageUpdateData {
  final int PackageId;
  final int branchId;
  final int packageCategoryId;
  final String packageName;
  final int numberOfDays;
  final int maximumNoOfPerson;
  final String quickItinerary;
  final double packagePricePerPerson;
  final bool status;
  final String taxJson; // JSON string of selected Tax IDs, e.g., "[1, 2]"
  // PackageImage is handled as File list separately for form-data
  final List<InclusionModel> inclusions;
  final List<ExclusionModel> exclusions;
  final String? packageDescription;
  final List<int> packageImageIdstoDelete;

  PackageUpdateData({
    required this.PackageId,
    required this.branchId,
    required this.packageCategoryId,
    required this.packageName,
    required this.numberOfDays,
    required this.maximumNoOfPerson,
    required this.quickItinerary,
    required this.packagePricePerPerson,
    required this.taxJson,
    required this.inclusions,
    required this.exclusions,
    this.packageDescription,
    required this.packageImageIdstoDelete, required this.status,
  });

  Map<String, dynamic> toJson() {
    return {
      'PackageId': PackageId,
      'BranchId': branchId,
      'PackageCategoryId': packageCategoryId,
      'PackageName': packageName,
      'NumberOfDays': numberOfDays,
      'MaximumNoOfPerson': maximumNoOfPerson,
      'QuickItinerary': quickItinerary,
      'PackagePricePerPerson': packagePricePerPerson,
      'TaxJson': taxJson,
      'PackageInclusionsJson': inclusions
          .map((i) => i.toJson())
          .toList(), // Convert list of objects to list of maps
      'PackageExclusionJson': exclusions
          .map((e) => e.toJson())
          .toList(), // Convert list of objects to list of maps
      'PackageDescription': packageDescription,
      'PackageImageIdstoDelete': packageImageIdstoDelete,
      'Status':status
    };
  }
}
