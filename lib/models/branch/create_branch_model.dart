class CreateBranchModel {
  final String branchName;
  final String? description;
  final double starRating;
  final String countryCode;
  final String telephoneNumber;
  final String email;
  final String gstNumber;
  final int organizationId;
  final BranchAddress? address;
  final List<Map<String, dynamic>>? bankDetailsJson;

  CreateBranchModel({
    required this.branchName,
    this.description,
    required this.starRating,
    required this.countryCode,
    required this.telephoneNumber,
    required this.email,
    required this.gstNumber,
    required this.organizationId,
     this.address,
    required this.bankDetailsJson,
  });

  Map<String, dynamic> toJson() {
    return {
      "BranchName": branchName,
      "Description": description,
      "StarRating": starRating,
      "CountryCode": countryCode,
      "TelephoneNumber": telephoneNumber,
      "Email": email,
      "Gstnumer": gstNumber,
      "OrganizationId": organizationId,
      "Address": address?.toJson(),
      "BankDetailsJson": bankDetailsJson ?? [],
    };
  }

}

class BranchAddress {
  final String country;
  final String state;
  final String city;
  final String addressLine1;
  final String? addressLine2;
  final String? addressLine3;
  final String? latitude;
  final String? longitude;
  final bool isActive;

  BranchAddress({
    required this.country,
    required this.state,
    required this.city,
    required this.addressLine1,
    this.addressLine2,
    this.addressLine3,
    this.latitude,
    this.longitude,
    required this.isActive,
  });

  Map<String, dynamic> toJson() {
    return {
      "Country": country,
      "State": state,
      "City": city,
      "AddressLine1": addressLine1,
      "AddressLine2": addressLine2,
      "AddressLine3": addressLine3,
      "Latitude": latitude,
      "Longitude": longitude,
      "IsActive": isActive,
    };
  }
}
