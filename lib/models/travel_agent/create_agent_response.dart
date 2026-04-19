class CreateTAgentResponse {
  final String message;
  final TAgentData data;

  CreateTAgentResponse({required this.message, required this.data});

  factory CreateTAgentResponse.fromJson(Map<String, dynamic> json) {
    return CreateTAgentResponse(
      message: json['message'] ?? '',
      data: TAgentData.fromJson(json['data']),
    );
  }
}

class TAgentData {
  final int id;
  final String agentName;
  final String agentType;
  final String contactPersonName;
  final int contactNumber;
  final int alternateNumber;
  final String address;
  final String commissionType;
  final int commissionValue;
  final String commissionAppliedOn;
  final String billingCycle;
  final String settlementType;
  final int creditLimit;
  final String paymentTerms;
  final DateTime createdDate;
  final int createdBy;
  final DateTime? updatedDate;
  final int? updatedBy;
  final bool status;

  TAgentData({
    required this.id,
    required this.agentName,
    required this.agentType,
    required this.contactPersonName,
    required this.contactNumber,
    required this.alternateNumber,
    required this.address,
    required this.commissionType,
    required this.commissionValue,
    required this.commissionAppliedOn,
    required this.billingCycle,
    required this.settlementType,
    required this.creditLimit,
    required this.paymentTerms,
    required this.createdDate,
    required this.createdBy,
    this.updatedDate,
    this.updatedBy,
    required this.status,
  });

  factory TAgentData.fromJson(Map<String, dynamic> json) {
    return TAgentData(
      id: json['id'] ?? 0,
      agentName: json['agentName'] ?? '',
      agentType: json['agentType'] ?? '',
      contactPersonName: json['contactPersonName'] ?? '',
      contactNumber: json['contactNumber'] ?? 0,
      alternateNumber: json['alternateNumber'] ?? 0,
      address: json['address'] ?? '',
      commissionType: json['commissionType'] ?? '',
      commissionValue: json['commissionValue'] ?? 0,
      commissionAppliedOn: json['commissionAppliedOn'] ?? '',
      billingCycle: json['billingCycle'] ?? '',
      settlementType: json['settlementType'] ?? '',
      creditLimit: json['creditLimit'] ?? 0,
      paymentTerms: json['paymentTerms'] ?? '',
      createdDate: DateTime.parse(json['createdDate']),
      createdBy: json['createdBy'] ?? 0,
      updatedDate: json['updatedDate'] != null
          ? DateTime.parse(json['updatedDate'])
          : null,
      updatedBy: json['updatedBy'],
      status: json['status'] ?? false,
    );
  }
}
