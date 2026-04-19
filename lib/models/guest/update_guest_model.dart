class GuestDetailUpdateModel {
  final int? guestDetailId;
  final int? customerId;
  final int? bookRoomMapId;
  final int? bookingId;
  final List<int>? documentIdsToDelete;

  final String? name;
  final String? gender;
  final String? email;
  final int? mobileNo;

  final String? specialRequest;
  final String? country;
  final String? state;
  final String? city;
  final String? address;
  final String? dateOfBirth;

  final bool? primaryGuest;
  final List<GuestDocument>? guestDocuments;

  GuestDetailUpdateModel({
    this.guestDetailId,
    this.customerId,
    this.bookRoomMapId,
    this.bookingId,
    this.name,
    this.gender,
    this.email,
    this.mobileNo,
    this.specialRequest,
    this.country,
    this.state,
    this.city,
    this.address,
    this.dateOfBirth,
    this.primaryGuest,
    this.guestDocuments,
    this.documentIdsToDelete,
  });

  factory GuestDetailUpdateModel.fromJson(Map<String, dynamic> json) {
    return GuestDetailUpdateModel(
      guestDetailId: json['guestDetailId'],
      customerId: json['customerId'],
      bookRoomMapId: json['bookRoomMapId'],
      bookingId: json['bookingId'],

      name: json['name'],
      gender: json['gender'],
      email: json['email'],

      mobileNo: json['mobileNo'] is int
          ? json['mobileNo']
          : int.tryParse(json['mobileNo']?.toString() ?? '0'),

      specialRequest: json['specialRequest'],
      country: json['country'],
      state: json['state'],
      city: json['city'],
      address: json['address'],
      dateOfBirth: json['dateOfBirth'],
      primaryGuest: json['primaryGuest'],

      guestDocuments: (json['guestDocuments'] as List<dynamic>?)
          ?.map((e) => GuestDocument.fromJson(e))
          .toList(),
      documentIdsToDelete: (json['documentIdsToDelete'] as List<dynamic>?)
          ?.map((e) => e as int)
          .toList(),


    );
  }

  Map<String, dynamic> toJson() {
    return {
      "guestDetailId": guestDetailId,
      "customerId": customerId,
      "bookRoomMapId": bookRoomMapId,
      "bookingId": bookingId,
      "name": name,
      "gender": gender,
      "email": email,
      "mobileNo": mobileNo,
      "specialRequest": specialRequest,
      "country": country,
      "state": state,
      "city": city,
      "address": address,
      "dateOfBirth": dateOfBirth,
      "primaryGuest": primaryGuest,
      "guestDocuments":
      guestDocuments?.map((doc) => doc.toJson()).toList() ?? [],
      "documentIdsToDelete": documentIdsToDelete ?? [],
    };
  }

}

class GuestDocument {
  final int? guestDocumentId;
  final double? size;
  final String? documentType;
  final String? idNumber;
  final String? document;
  final String? paymentReference;

  GuestDocument({
    this.guestDocumentId,
    this.size,
    this.documentType,
    this.idNumber,
    this.document,
    this.paymentReference,
  });

  factory GuestDocument.fromJson(Map<String, dynamic> json) {
    return GuestDocument(
      guestDocumentId: json['guestDocumentId'],
      size: (json['size'] as num?)?.toDouble(),
      documentType: json['documentType'],
      idNumber: json['idNumber'],
      document: json['document'],
      paymentReference: json['paymentReference'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "guestDocumentId": guestDocumentId ?? 0,
      "size": size ?? 0,
      "documentType": documentType ?? "",
      "idNumber": idNumber ?? "",
      "document": document ?? "",
      "paymentReference": paymentReference ?? "",
    };
  }
}

