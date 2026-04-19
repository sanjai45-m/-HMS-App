class CreateTAgentRequest {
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

  CreateTAgentRequest({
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
  });

  Map<String, dynamic> toJson() => {
    "agentName": agentName,
    "agentType": agentType,
    "contactPersonName": contactPersonName,
    "contactNumber": contactNumber,
    "alternateNumber": alternateNumber,
    "address": address,
    "commissionType": commissionType,
    "commissionValue": commissionValue,
    "commissionAppliedOn": commissionAppliedOn,
    "billingCycle": billingCycle,
    "settlementType": settlementType,
    "creditLimit": creditLimit,
    "paymentTerms": paymentTerms,
  };
}

class UpdateTAgentRequest {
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
  final bool status;


  UpdateTAgentRequest({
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
    required this.paymentTerms, required this.status,
  });

  Map<String, dynamic> toJson() => {
    "agentName": agentName,
    "agentType": agentType,
    "contactPersonName": contactPersonName,
    "contactNumber": contactNumber,
    "alternateNumber": alternateNumber,
    "address": address,
    "commissionType": commissionType,
    "commissionValue": commissionValue,
    "commissionAppliedOn": commissionAppliedOn,
    "billingCycle": billingCycle,
    "settlementType": settlementType,
    "creditLimit": creditLimit,
    "paymentTerms": paymentTerms,
    "status": status,
  };
}
