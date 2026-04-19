class CreateVendorModel {
  final String firstName;
  final String lastName;
  final String companyName;
  final int primaryPhone;
  final String primaryEmail;
  final String webSite;
  final double openingBalance;
  final String panNumber;
  final String paymentTerms;
  final bool isMsmeRegistered;
  final String contactPerson;
  final int contactPersonPhone;
  final String addressDetails;

  CreateVendorModel({
    required this.firstName,
    required this.lastName,
    required this.companyName,
    required this.primaryPhone,
    required this.primaryEmail,
    required this.webSite,
    required this.openingBalance,
    required this.panNumber,
    required this.paymentTerms,
    required this.isMsmeRegistered,
    required this.contactPerson,
    required this.contactPersonPhone,
    required this.addressDetails,
  });

  Map<String, dynamic> toJson() {
    return {
      "firstName": firstName,
      "lastName": lastName,
      "companyName": companyName,
      "primaryPhone": primaryPhone,
      "primaryEmail": primaryEmail,
      "webSite": webSite,
      "openingBalance": openingBalance,
      "panNumber": panNumber,
      "paymentTerms": paymentTerms,
      "isMsmeRegistered": isMsmeRegistered,
      "contactPerson": contactPerson,
      "contactPersonPhone": contactPersonPhone,
      "addressDetails": addressDetails,
    };
  }
}
