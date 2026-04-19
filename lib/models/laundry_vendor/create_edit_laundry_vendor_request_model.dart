class CreateLaundryVendorRequest {
  final String vendorName;
  final String gstNumber;
  final String contactPersonName;
  final String contactNumber;
  final String address;
  final String email;

  CreateLaundryVendorRequest({
    required this.vendorName,
    required this.gstNumber,
    required this.contactPersonName,
    required this.contactNumber,
    required this.address,
    required this.email,
  });

  Map<String, dynamic> toJson() => {
    "vendorName": vendorName,
    "gstNumber": gstNumber,
    "contactPerson": contactPersonName,
    "mobileNumber": contactNumber,
    "address": address,
    "email": email,
  };
}

class UpdateLaundryVendorRequest {
  final int laundryVendorId;
  final String vendorName;
  final String gstNumber;
  final String contactPersonName;
  final String contactNumber;
  final String address;
  final String email;
  final bool status;

  UpdateLaundryVendorRequest({
    required this.laundryVendorId,
    required this.vendorName,
    required this.gstNumber,
    required this.contactPersonName,
    required this.contactNumber,
    required this.address,
    required this.email,
    required this.status,
  });

  Map<String, dynamic> toJson() => {
    "laundryVendorId": laundryVendorId,
    "vendorName": vendorName,
    "gstNumber": gstNumber,
    "contactPerson": contactPersonName,
    "mobileNumber": contactNumber,
    "address": address,
    "email": email,
    "status": status,
  };
}
