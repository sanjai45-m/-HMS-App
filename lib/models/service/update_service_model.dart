class UpdateServiceModel {
  final int serviceId;
  final String serviceName;
  final int? serviceCategoryId;
  final String? description;
  final String? code;
  final double serviceCost;
  final bool isFreeService;
  final bool status;
  final String taxJson;

  UpdateServiceModel({
    required this.serviceId,
    required this.serviceName,
    this.serviceCategoryId,
    this.description,
    this.code,
    required this.serviceCost,
    required this.isFreeService,
    required this.status,
    required this.taxJson,
  });

  Map<String, dynamic> toJson() {
    return {
      'serviceId': serviceId,
      'serviceName': serviceName,
      'serviceCategoryId': serviceCategoryId,
      'description': description,
      'code': code,
      'serviceCost': serviceCost,
      'isFreeService': isFreeService,
      'status': status,
      'taxJson': taxJson,
    };
  }
}
