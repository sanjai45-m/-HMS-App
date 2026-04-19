class CancellationPolicyRule {
  final int? cancellationPolicyId;
  final double? day;
  final double? percentage;

  CancellationPolicyRule({
    this.cancellationPolicyId,
    this.day,
    this.percentage,
  });

  factory CancellationPolicyRule.fromJson(Map<String, dynamic> json) {
    return CancellationPolicyRule(
      cancellationPolicyId: json['cancellationPolicyId'] as int?,
      day: (json['day'] as num?)?.toDouble(),
      percentage: (json['percentage'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'cancellationPolicyId': cancellationPolicyId,
      'day': day,
      'percentage': percentage,
    };
  }
}
class WebConfiguration {
  final String message;
  final Config config;

  WebConfiguration({
    required this.message,
    required this.config,
  });

  factory WebConfiguration.fromJson(Map<String, dynamic> json) {
    return WebConfiguration(
      message: json['message'],
      config: Config.fromJson(json['config']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'message': message,
      'config': config.toJson(),
    };
  }
}

class Config {
  final int configurationId;
  final int organizationId;
  final String invoiceHeading;
  final String invoiceName;
  final String gstin;
  final String checkInTime;
  final String checkOutTime;
  final int maximumReservation;
  final String invoiceLogo;
  final String invoiceAddress;
  final String specialInstructions;
  final String propertyRules;
  final String cancellationPolicy;
  final int? mobileNo;
  final String email;
  final String faceBook;
  final String instagram;
  final String twitter;
  final String googleMapUrl;
  final bool taxSplitUp;
  final bool averageRate;
  final bool maximumRate;
  final bool minimumRate;
  final bool openForBooking;
  final List<CancellationPolicyRule> cancellationPolicyRules;

  Config({
    required this.configurationId,
    required this.organizationId,
    required this.invoiceHeading,
    required this.invoiceName,
    required this.gstin,
    required this.checkInTime,
    required this.checkOutTime,
    required this.maximumReservation,
    required this.invoiceLogo,
    required this.invoiceAddress,
    required this.specialInstructions,
    required this.propertyRules,
    required this.cancellationPolicy,
    this.mobileNo,
    required this.email,
    required this.faceBook,
    required this.instagram,
    required this.twitter,
    required this.googleMapUrl,
    required this.taxSplitUp,
    required this.averageRate,
    required this.maximumRate,
    required this.minimumRate,
    required this.openForBooking,
    required this.cancellationPolicyRules,
  });

  factory Config.fromJson(Map<String, dynamic> json) {
    return Config(
      configurationId: json['configurationId'] ?? 0,
      organizationId: json['organizationId'] ?? 0,
      invoiceHeading: json['invoiceHeading'] ?? '',
      invoiceName: json['invoiceName'] ?? '',
      gstin: json['gstin'] ?? '',
      checkInTime: json['checkInTime'] ?? '',
      checkOutTime: json['checkOutTime'] ?? '',
      maximumReservation: json['maximumReservation'] ?? 0,
      invoiceLogo: json['invoiceLogo'] ?? '',
      invoiceAddress: json['invoiceAddress'] ?? '',
      specialInstructions: json['specialInstructions'] ?? '',
      propertyRules: json['propertyRules'] ?? '',
      cancellationPolicy: json['cancellationPolicy'] ?? '',
      mobileNo: json['mobileNo'],
      email: json['email'] ?? '',
      faceBook: json['faceBook'] ?? '',
      instagram: json['instagram'] ?? '',
      twitter: json['twitter'] ?? '',
      googleMapUrl: json['googleMapUrl'] ?? '',
      taxSplitUp: json['taxSplitUp'] ?? false,
      averageRate: json['averageRate'] ?? false,
      maximumRate: json['maximumRate'] ?? false,
      minimumRate: json['minimumRate'] ?? false,
      openForBooking: json['openForBooking'] ?? false,
      cancellationPolicyRules: (json['cancellationPolicyRules'] as List<dynamic>?)
          ?.map((item) => CancellationPolicyRule.fromJson(item))
          .toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'configurationId': configurationId,
      'organizationId': organizationId,
      'invoiceHeading': invoiceHeading,
      'invoiceName': invoiceName,
      'gstin': gstin,
      'checkInTime': checkInTime,
      'checkOutTime': checkOutTime,
      'maximumReservation': maximumReservation,
      'invoiceLogo': invoiceLogo,
      'invoiceAddress': invoiceAddress,
      'specialInstructions': specialInstructions,
      'propertyRules': propertyRules,
      'cancellationPolicy': cancellationPolicy,
      'mobileNo': mobileNo,
      'email': email,
      'faceBook': faceBook,
      'instagram': instagram,
      'twitter': twitter,
      'googleMapUrl': googleMapUrl,
      'taxSplitUp': taxSplitUp,
      'averageRate': averageRate,
      'maximumRate': maximumRate,
      'minimumRate': minimumRate,
      'openForBooking': openForBooking,
      'cancellationPolicyRules': cancellationPolicyRules.map((rule) => rule.toJson()).toList(),
    };
  }
}