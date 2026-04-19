class Vendor {
  int vendorId;
  String firstName;
  String lastName;
  String companyName;
  int primaryPhone;
  String primaryEmail;
  String webSite;
  double openingBalance;
  String panNumber;
  String gstIn;

  String paymentTerms;
  bool isMsmeRegistered;
  String contactPerson;
  int contactPersonPhone;
  String addressDetails;
  bool status;
  String createdDate;
  String updatedDate;

  Vendor({
    required this.vendorId,
    required this.firstName,
    required this.lastName,
    required this.companyName,
    required this.primaryPhone,
    required this.primaryEmail,
    required this.webSite,
    required this.openingBalance,
    required this.panNumber,
    required this.gstIn,
    required this.paymentTerms,
    required this.isMsmeRegistered,
    required this.contactPerson,
    required this.contactPersonPhone,
    required this.addressDetails,
    required this.status,
    required this.createdDate,
    required this.updatedDate,
  });

  Vendor.fromJson(Map<String, dynamic> json)
    : vendorId = json['vendorId'],
      firstName = json['firstName'],
      lastName = json['lastName'],
      companyName = json['companyName'],
      primaryPhone = json['primaryPhone'],
      primaryEmail = json['primaryEmail'],
      webSite = json['webSite'],
      openingBalance = json['openingBalance'],
      panNumber = json['panNumber'],
      paymentTerms = json['paymentTerms'],
      isMsmeRegistered = json['isMsmeRegistered'],
      contactPerson = json['contactPerson']??'N/A',
      contactPersonPhone = json['contactPersonPhone']??'N/A',
      addressDetails = json['addressDetails'],
      status = json['status'],
        gstIn = json['gstIn'],
      createdDate = json['createdDate'],
      updatedDate = json['updatedDate'];

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['vendorId'] = vendorId;
    data['firstName'] = firstName;
    data['lastName'] = lastName;
    data['companyName'] = companyName;
    data['primaryPhone'] = primaryPhone;
    data['primaryEmail'] = primaryEmail;
    data['webSite'] = webSite;
    data['openingBalance'] = openingBalance;
    data['panNumber'] = panNumber;
    data['paymentTerms'] = paymentTerms;
    data['isMsmeRegistered'] = isMsmeRegistered;
    data['contactPerson'] = contactPerson;
    data['contactPersonPhone'] = contactPersonPhone;
    data['addressDetails'] = addressDetails;
    data['status'] = status;
    data['createdDate'] = createdDate;
    data['updatedDate'] = updatedDate;
    data['gstIn'] = gstIn;
    return data;
  }

  // Helper methods to safely convert to string
  String get primaryPhoneString {
    if (primaryPhone == null) return '';
    return primaryPhone.toString();
  }

  String get contactPersonPhoneString {
    if (contactPersonPhone == null) return 'N/A';
    return contactPersonPhone.toString();
  }

  String get openingBalanceString {
    if (openingBalance == null) return '0';
    return openingBalance.toString();
  }
}
