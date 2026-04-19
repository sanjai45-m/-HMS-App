// payroll/addon/addon_model.dart

class AddonModel {
  final int? addOnId;
  final String? addOnName;
  final String? description;
  final int? branchId;
  final String? branchName;
  final double? price;
  final bool? status;
  final double? totalPrice;
  final List<AddonTax>? tax;
  final List<MappedAddon>? mappedAddons;

  AddonModel({
    this.addOnId,
    this.addOnName,
    this.description,
    this.branchId,
    this.branchName,
    this.price,
    this.status,
    this.totalPrice,
    this.tax,
    this.mappedAddons,
  });

  factory AddonModel.fromJson(Map<String, dynamic> json) {
    return AddonModel(
      addOnId: json['addOnId'],
      addOnName: json['addOnName'],
      description: json['description'],
      branchId: json['branchId'],
      branchName: json['branchName'],
      price: (json['price'] as num?)?.toDouble(),
      status: json['status'],
      totalPrice: (json['totalPrice'] as num?)?.toDouble(),
      tax: (json['tax'] as List<dynamic>?)
          ?.map((item) => AddonTax.fromJson(item as Map<String, dynamic>))
          .toList(),
      mappedAddons: (json['mappedAddons'] as List<dynamic>?)
          ?.map((item) => MappedAddon.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  // Check if this addon is available for a specific room type
  bool isAvailableForRoomType(String roomTypeName) {
    if (mappedAddons != null) {
      for (var mappedAddon in mappedAddons!) {
        if (mappedAddon.title == "Room Types" &&
            mappedAddon.names?.contains(roomTypeName) == true) {
          return true;
        }
      }
    }
    return false;
  }
}

class AddonTax {
  final int? taxId;
  final String? taxName;
  final double? taxPercentage;

  AddonTax({this.taxId, this.taxName, this.taxPercentage});

  factory AddonTax.fromJson(Map<String, dynamic> json) {
    return AddonTax(
      taxId: json['taxId'],
      taxName: json['taxName'],
      taxPercentage: (json['taxPercentage'] as num?)?.toDouble(),
    );
  }
}

class MappedAddon {
  final String? title;
  final List<String>? names;

  MappedAddon({this.title, this.names});

  factory MappedAddon.fromJson(Map<String, dynamic> json) {
    return MappedAddon(
      title: json['title'],
      names: (json['names'] as List<dynamic>?)?.cast<String>(),
    );
  }
}
