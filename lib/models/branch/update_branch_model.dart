class UpdateBranchModel {
  final int branchId;
  final String branchName;
  final String? description;
  final double starRating;
  final String countryCode;
  final String telephoneNumber;
  final List<int>? imageIdsToDelete;
  final String email;
  final bool isActive;
  final String gstNumber;
  final int organizationId;
  final UpdateBranchAddress? address;
  final List<Map<String, dynamic>>? bankDetailsJson;

  UpdateBranchModel({
    required this.branchId,
    required this.branchName,
    this.description,
    required this.starRating,
    required this.countryCode,
    required this.telephoneNumber,
    this.imageIdsToDelete,
    required this.email,
    required this.isActive,
    required this.gstNumber,
    required this.organizationId,
    this.address,
    required this.bankDetailsJson,
  });

  Map<String, dynamic> toJson() {
    return {
      "BranchId": branchId,
      "BranchName": branchName,
      "Description": description,
      "StarRating": starRating,
      "CountryCode": countryCode,
      "TelephoneNumber": telephoneNumber,
      "ImageIdsToDelete": imageIdsToDelete,
      "Email": email,
      "IsActive": isActive,
      "Gstnumber": gstNumber,
      "OrganizationId": organizationId,
      "Address": address?.toJson(),
      "BankDetailsJson": bankDetailsJson,
    };
  }
}

class UpdateBranchAddress {
  final int addressId;
  final String country;
  final String state;
  final String city;
  final String addressLine1;
  final String? addressLine2;
  final String? addressLine3;
  final String? latitude;
  final String? longitude;
  final bool isActive;

  UpdateBranchAddress({
    required this.addressId,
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
      "AddressId": addressId,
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
