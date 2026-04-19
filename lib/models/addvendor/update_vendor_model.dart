class UpdateVendorModel {
  int? vendorId;
  String? firstName;
  String? lastName;
  String? companyName;
  int? primaryPhone;
  String? primaryEmail;
  String? webSite;
  double? openingBalance;
  String? panNumber;
  String? gstIn;
  String? paymentTerms;
  bool? isMsmeRegistered;
  String? contactPerson;
  int? contactPersonPhone;
  String? addressDetails;
  bool? status;

  UpdateVendorModel({
    this.vendorId,
    this.firstName,
    this.lastName,
    this.companyName,
    this.primaryPhone,
    this.primaryEmail,
    this.webSite,
    this.openingBalance,
    this.panNumber,
    this.gstIn,
    this.paymentTerms,
    this.isMsmeRegistered,
    this.contactPerson,
    this.contactPersonPhone,
    this.addressDetails,
    this.status,
  });

  UpdateVendorModel.fromJson(Map<String, dynamic> json) {
    vendorId = json['vendorId'];
    firstName = json['firstName'];
    lastName = json['lastName'];
    companyName = json['companyName'];
    primaryPhone = json['primaryPhone'];
    primaryEmail = json['primaryEmail'];
    webSite = json['webSite'];
    openingBalance = json['openingBalance'];
    panNumber = json['panNumber'];
    gstIn = json['gstIn'];
    paymentTerms = json['paymentTerms'];
    isMsmeRegistered = json['isMsmeRegistered'];
    contactPerson = json['contactPerson'];
    contactPersonPhone = json['contactPersonPhone'];
    addressDetails = json['addressDetails'];
    status = json['status'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['vendorId'] = this.vendorId;
    data['firstName'] = this.firstName;
    data['lastName'] = this.lastName;
    data['companyName'] = this.companyName;
    data['primaryPhone'] = this.primaryPhone;
    data['primaryEmail'] = this.primaryEmail;
    data['webSite'] = this.webSite;
    data['openingBalance'] = this.openingBalance;
    data['panNumber'] = this.panNumber;
    data['gstIn'] = this.gstIn;
    data['paymentTerms'] = this.paymentTerms;
    data['isMsmeRegistered'] = this.isMsmeRegistered;
    data['contactPerson'] = this.contactPerson;
    data['contactPersonPhone'] = this.contactPersonPhone;
    data['addressDetails'] = this.addressDetails;
    data['status'] = this.status;
    return data;
  }
}
