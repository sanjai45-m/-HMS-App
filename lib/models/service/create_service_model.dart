// payroll/service/create_service_model.dart

class CreateServiceModel {
  final int serviceCategoryId;
  final String serviceName;
  final String description;
  final String code;
  final bool isFreeService;
  final double serviceCost;
  final String taxJson;

  CreateServiceModel({
    required this.serviceCategoryId,
    required this.serviceName,
    required this.description,
    required this.code,
    required this.isFreeService,
    required this.serviceCost,
    required this.taxJson,
  });

  Map<String, dynamic> toJson() {
    return {
      'serviceCategoryId': serviceCategoryId,
      'serviceName': serviceName,
      'description': description,
      'code': code,
      'isFreeService': isFreeService,
      'serviceCost': serviceCost,
      'taxJson': taxJson,
    };
  }

  @override
  String toString() {
    return 'CreateServiceModel(serviceCategoryId: $serviceCategoryId, serviceName: $serviceName, description: $description, code: $code, isFreeService: $isFreeService, serviceCost: $serviceCost, taxJson: $taxJson)';
  }
}
