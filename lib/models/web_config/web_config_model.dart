// models/web_config_model.dart
import 'dart:io';

class WebConfigModel {
  int? configurationId;
  int organizationId;
  String invoiceHeading;
  String invoiceName;
  String gstin;
  String checkInTime;
  String checkOutTime;
  int maximumReservation;
  String invoiceAddress;
  String? specialInstructions;
  String? propertyRules;
  String? cancellationPolicy;
  String? mobileNo;
  String? email;
  String? facebook;
  String? instagram;
  String? twitter;
  String? googleMapUrl;
  bool taxSplitUp;
  bool averageRate;
  bool maximumRate;
  bool minimumRate;
  bool openForBooking;
  List<CancellationRuleModel>? cancellationPolicyRules;
  File? InvoiceLogo;
  File? signatureImage;

  WebConfigModel({
    this.configurationId,
    required this.organizationId,
    required this.invoiceHeading,
    required this.invoiceName,
    required this.gstin,
    required this.checkInTime,
    required this.checkOutTime,
    required this.maximumReservation,
    required this.invoiceAddress,
    this.specialInstructions,
    this.propertyRules,
    this.cancellationPolicy,
    this.mobileNo,
    this.email,
    this.facebook,
    this.instagram,
    this.twitter,
    this.googleMapUrl,
    required this.taxSplitUp,
    required this.averageRate,
    required this.maximumRate,
    required this.minimumRate,
    this.cancellationPolicyRules,
    this.InvoiceLogo,
    this.signatureImage,
    required this.openForBooking,
  });

  Map<String, dynamic> toJson() {
    return {
      'ConfigurationId': configurationId,
      'OrganizationId': organizationId,
      'InvoiceHeading': invoiceHeading,
      'InvoiceName': invoiceName,
      'GSTIN': gstin,
      'CheckInTime': checkInTime,
      'CheckOutTime': checkOutTime,
      'MaximumReservation': maximumReservation,
      'InvoiceAddress': invoiceAddress,
      'SpecialInstructions': specialInstructions ?? '',
      'PropertyRules': propertyRules ?? '',
      'CancellationPolicy': cancellationPolicy ?? '',
      'MobileNo': mobileNo ?? '',
      'Email': email ?? '',
      'FaceBook': facebook ?? '',
      'Instagram': instagram ?? '',
      'Twitter': twitter ?? '',
      'GoogleMapUrl': googleMapUrl ?? '',
      'TaxSplitUp': taxSplitUp,
      'AverageRate': averageRate,
      'MaximumRate': maximumRate,
      'MinimumRate': minimumRate,
      'CancellationPolicyRules': cancellationPolicyRules?.map((rule) => rule.toJson()).toList() ?? [],
      'InvoiceLogo': InvoiceLogo?.path ?? '',
      'SignatureImage': signatureImage?.path ?? '',
      'OpenForBooking': openForBooking,

    };
  }

  factory WebConfigModel.fromJson(Map<String, dynamic> json) {
    return WebConfigModel(
      configurationId: json['ConfigurationId'],
      organizationId: json['OrganizationId'],
      invoiceHeading: json['InvoiceHeading'],
      invoiceName: json['InvoiceName'],
      gstin: json['GSTIN'],
      checkInTime: json['CheckInTime'],
      checkOutTime: json['CheckOutTime'],
      maximumReservation: json['MaximumReservation'],
      invoiceAddress: json['InvoiceAddress'],
      specialInstructions: json['SpecialInstructions'],
      propertyRules: json['PropertyRules'],
      cancellationPolicy: json['CancellationPolicy'],
      mobileNo: json['MobileNo'],
      email: json['Email'],
      facebook: json['FaceBook'],
      instagram: json['Instagram'],
      twitter: json['Twitter'],
      googleMapUrl: json['GoogleMapUrl'],
      taxSplitUp: json['TaxSplitUp'] ?? false,
      averageRate: json['AverageRate'] ?? false,
      maximumRate: json['MaximumRate'] ?? false,
      minimumRate: json['MinimumRate'] ?? false,
      cancellationPolicyRules: json['CancellationPolicyRules'],
      openForBooking: json['OpenForBooking'] ?? false,
      InvoiceLogo: json['InvoiceLogo'] != null ? File(json['InvoiceLogo']) : null,

    );
  }
}

// models/cancellation_rule_model.dart
class CancellationRuleModel {
  int? cancellationPolicyId;
  int? day;
  double? percentage;

  CancellationRuleModel({
    this.cancellationPolicyId,
    this.day,
    this.percentage,
  });

  factory CancellationRuleModel.fromJson(Map<String, dynamic> json) {
    return CancellationRuleModel(
      cancellationPolicyId: json['CancellationPolicyId'],
      day: json['Day'],
      percentage: json['Percentage'] != null
          ? (json['Percentage'] as num).toDouble()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'CancellationPolicyId': cancellationPolicyId,
      'Day': day,
      'Percentage': percentage,
    };
  }
}
