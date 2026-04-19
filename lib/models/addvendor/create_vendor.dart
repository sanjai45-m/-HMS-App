class CreateVendorModel {
  final String firstName;
  final String lastName;
  final String companyName;
  final String primaryEmail;
  final int primaryPhone;
  final String? webSite;
  final double openingBalance; // Changed from nullable to required
  final String? panNumber;
  final String? gstIn;
  final String? paymentTerms;
  final bool isMsmeRegistered; // Added this field
  final String? addressDetails;
  final String? contactPerson;
  final int? contactPersonPhone;
  final bool status; // Added this field

  CreateVendorModel({
    required this.firstName,
    required this.lastName,
    required this.companyName,
    required this.primaryEmail,
    required this.primaryPhone,
    this.webSite,
    required this.openingBalance, // Now required
    this.panNumber,
    this.gstIn,
    this.paymentTerms,
    required this.isMsmeRegistered, // Required field
    this.addressDetails,
    this.contactPerson,
    this.contactPersonPhone,
    required this.status, // Required field
  });

  Map<String, dynamic> toJson() {
    return {
      'firstName': firstName,
      'lastName': lastName,
      'companyName': companyName,
      'primaryEmail': primaryEmail,
      'primaryPhone': primaryPhone,
      'webSite': webSite,
      'openingBalance': openingBalance,
      'panNumber': panNumber,
      'gstIn': gstIn,
      'paymentTerms': paymentTerms,
      'isMsmeRegistered': isMsmeRegistered,
      'addressDetails': addressDetails,
      'contactPerson': contactPerson,
      'contactPersonPhone': contactPersonPhone,
      'status': status,
    };
  }

  factory CreateVendorModel.fromJson(Map<String, dynamic> json) {
    return CreateVendorModel(
      firstName: json['firstName'],
      lastName: json['lastName'],
      companyName: json['companyName'],
      primaryEmail: json['primaryEmail'],
      primaryPhone: json['primaryPhone'],
      webSite: json['webSite'],
      openingBalance: (json['openingBalance'] ?? 0).toDouble(),
      panNumber: json['panNumber'],
      gstIn: json['gstIn'],
      paymentTerms: json['paymentTerms'],
      isMsmeRegistered: json['isMsmeRegistered'] ?? false,
      addressDetails: json['addressDetails'],
      contactPerson: json['contactPerson'],
      contactPersonPhone: json['contactPersonPhone'],
      status: json['status'] ?? true,
    );
  }
}
