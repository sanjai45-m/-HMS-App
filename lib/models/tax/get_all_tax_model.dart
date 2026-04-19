class GetAllTaxModel {
  final List<Tax> tax;

  GetAllTaxModel({required this.tax});

  factory GetAllTaxModel.fromJson(Map<String, dynamic> json) {
    var taxList = json['tax'] as List? ?? [];
    return GetAllTaxModel(
      tax: taxList.map((taxJson) => Tax.fromJson(taxJson)).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'tax': tax.map((tax) => tax.toJson()).toList()};
  }
}

class Tax {
  final int taxId;
  final String taxName;
  final String description;
  final double percentage;
  final bool status;
  final int branchId;
  final String branchName;
  final List<MappedTax> mappedTaxes;

  Tax({
    required this.taxId,
    required this.taxName,
    required this.description,
    required this.percentage,
    required this.status,
    required this.branchId,
    required this.branchName,
    required this.mappedTaxes,
  });

  factory Tax.fromJson(Map<String, dynamic> json) {
    var mappedTaxesList = json['mappedTaxes'] as List? ?? [];
    return Tax(
      taxId: json['taxId'] as int? ?? 0,
      taxName: json['taxName'] as String? ?? '',
      description: json['description'] as String? ?? '',
      percentage: (json['percentage'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] as bool? ?? false,
      branchId: json['branchId'] as int? ?? 0,
      branchName: json['branchName'] as String? ?? '',
      mappedTaxes: mappedTaxesList
          .map((taxJson) => MappedTax.fromJson(taxJson))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'taxId': taxId,
      'taxName': taxName,
      'description': description,
      'percentage': percentage,
      'status': status,
      'branchId': branchId,
      'branchName': branchName,
      'mappedTaxes': mappedTaxes.map((tax) => tax.toJson()).toList(),
    };
  }
}

class MappedTax {
  final String title;
  final List<String> names;

  MappedTax({required this.title, required this.names});

  factory MappedTax.fromJson(Map<String, dynamic> json) {
    var namesList = json['names'] as List? ?? [];
    return MappedTax(
      title: json['title'] as String? ?? '',
      names: namesList.map((name) => name.toString()).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'title': title, 'names': names};
  }
}
