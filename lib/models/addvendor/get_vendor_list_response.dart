class GetVendorListResponseModel {
  String? message;
  Data? data;

  GetVendorListResponseModel({this.message, this.data});

  GetVendorListResponseModel.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    data = json['data'] != null ? new Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['message'] = this.message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  List<Vendors>? vendors;
  Null? pagination;

  Data({this.vendors, this.pagination});

  Data.fromJson(Map<String, dynamic> json) {
    if (json['vendors'] != null) {
      vendors = <Vendors>[];
      json['vendors'].forEach((v) {
        vendors!.add(new Vendors.fromJson(v));
      });
    }
    pagination = json['pagination'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.vendors != null) {
      data['vendors'] = this.vendors!.map((v) => v.toJson()).toList();
    }
    data['pagination'] = this.pagination;
    return data;
  }
}

class Vendors {
  int? vendorId;
  String? firstName;
  String? lastName;
  String? companyName;
  dynamic primaryPhone; // Change from int? to dynamic
  String? primaryEmail;
  String? webSite;
  dynamic openingBalance; // Change from int? to dynamic
  String? panNumber;
  String? gstIn;
  String? paymentTerms;
  bool? isMsmeRegistered;
  String? contactPerson;
  dynamic contactPersonPhone; // Change from int? to dynamic
  String? addressDetails;
  bool? status;
  String? createdDate;
  String? updatedDate;

  Vendors({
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
    this.createdDate,
    this.updatedDate,
  });

  Vendors.fromJson(Map<String, dynamic> json) {
    vendorId = json['vendorId'];
    firstName = json['firstName'];
    lastName = json['lastName'];
    companyName = json['companyName'];
    primaryPhone = json['primaryPhone']; // Accept any type
    primaryEmail = json['primaryEmail'];
    webSite = json['webSite'];
    openingBalance = json['openingBalance']; // Accept any type
    panNumber = json['panNumber'];
    gstIn = json['gstIn'];
    paymentTerms = json['paymentTerms'];
    isMsmeRegistered = json['isMsmeRegistered'];
    contactPerson = json['contactPerson'];
    contactPersonPhone = json['contactPersonPhone']; // Accept any type
    addressDetails = json['addressDetails'];
    status = json['status'];

    createdDate = json['createdDate'];
    updatedDate = json['updatedDate'];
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
    data['gstIn'] = this.gstIn;
    data['panNumber'] = this.panNumber;
    data['paymentTerms'] = this.paymentTerms;
    data['isMsmeRegistered'] = this.isMsmeRegistered;
    data['contactPerson'] = this.contactPerson;
    data['contactPersonPhone'] = this.contactPersonPhone;
    data['addressDetails'] = this.addressDetails;
    data['status'] = this.status;
    data['createdDate'] = this.createdDate;
    data['updatedDate'] = this.updatedDate;
    return data;
  }

  // Helper methods to safely convert to string
  String get primaryPhoneString {
    if (primaryPhone == null) return '';
    return primaryPhone.toString();
  }

  String get contactPersonPhoneString {
    if (contactPersonPhone == null) return '';
    return contactPersonPhone.toString();
  }

  String get openingBalanceString {
    if (openingBalance == null) return '0';
    return openingBalance.toString();
  }
}
