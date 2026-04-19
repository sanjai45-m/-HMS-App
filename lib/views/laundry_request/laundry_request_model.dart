class LaundryItemModel {
  final int? laundryRequestProductId;
  final int productId;
  final int serviceId;
  final String name;
  final String serviceType;
  final String imageAsset;
  final double rate;
  int quantity;

  LaundryItemModel({
    this.laundryRequestProductId,
    required this.productId,
    required this.serviceId,
    required this.name,
    required this.serviceType,
    required this.imageAsset,
    required this.rate,
    required this.quantity,
  });
  double get total => rate * quantity;

  LaundryItemModel copyWith({
    int? laundryRequestProductId,
    int? productId,
    int? serviceId,
    String? name,
    String? serviceType,
    String? imageAsset,
    double? rate,
    int? quantity,
  }) {
    return LaundryItemModel(
      laundryRequestProductId:
          laundryRequestProductId ?? this.laundryRequestProductId,
      productId: productId ?? this.productId,
      serviceId: serviceId ?? this.serviceId,
      name: name ?? this.name,
      serviceType: serviceType ?? this.serviceType,
      imageAsset: imageAsset ?? this.imageAsset,
      rate: rate ?? this.rate,
      quantity: quantity ?? this.quantity,
    );
  }
}

class LaundryRequestModel {
  final int laundryRequestId;
  final int bookingRoomMapId;
  final String requestNo;
  final int roomId;
  final String roomNo;
  final String guestName;
  final String guestMobile;
  final String createdBy;
  final String remarks;
  final String requestDate; // Formatted date
  final DateTime rawRequestDate; // Add this
  final String expectedDelivery; // Formatted date
  final DateTime rawExpectedDeliveryDate; // Add this
  final String billingStatus;
  final String deliveryStatus;
  final List<LaundryItemModel> items;
  final bool isCompleted;
  final bool isDelivered;
  final int contactNo;

  LaundryRequestModel({
    required this.laundryRequestId,
    required this.bookingRoomMapId,
    required this.requestNo,
    required this.roomId,
    required this.roomNo,
    required this.guestName,
    required this.guestMobile,
    required this.createdBy,
    required this.remarks,
    required this.requestDate,
    required this.rawRequestDate, // Add this
    required this.expectedDelivery,
    required this.rawExpectedDeliveryDate, // Add this
    required this.billingStatus,
    required this.deliveryStatus,
    required List<LaundryItemModel> items,
    this.isCompleted = false,
    this.isDelivered = false,
    required this.contactNo,
  }) : items = List<LaundryItemModel>.unmodifiable(items);

  int get totalItems => items.fold<int>(
    0,
    (previousValue, element) => previousValue + element.quantity,
  );

  double get subtotal => items.fold<double>(
    0,
    (previousValue, element) => previousValue + element.total,
  );

  double get total => subtotal;
  LaundryRequestModel copyWith({
    int? laundryRequestId,
    int? bookingRoomMapId,
    String? requestNo,
    String? roomNo,
    String? guestName,
    String? guestMobile,
    String? createdBy,
    String? remarks,
    String? requestDate,
    DateTime? rawRequestDate, // Add this
    String? expectedDelivery,
    DateTime? rawExpectedDeliveryDate, // Add this
    String? billingStatus,
    String? deliveryStatus,
    List<LaundryItemModel>? items,
    bool? isCompleted,
    bool? isDelivered,
  }) {
    return LaundryRequestModel(
      laundryRequestId: laundryRequestId ?? this.laundryRequestId,
      bookingRoomMapId: bookingRoomMapId ?? this.bookingRoomMapId,
      requestNo: requestNo ?? this.requestNo,
      roomId: roomId ?? this.roomId,
      roomNo: roomNo ?? this.roomNo,
      guestName: guestName ?? this.guestName,
      guestMobile: guestMobile ?? this.guestMobile,
      createdBy: createdBy ?? this.createdBy,
      remarks: remarks ?? this.remarks,
      requestDate: requestDate ?? this.requestDate,
      rawRequestDate: rawRequestDate ?? this.rawRequestDate, // Add this
      expectedDelivery: expectedDelivery ?? this.expectedDelivery,
      rawExpectedDeliveryDate:
          rawExpectedDeliveryDate ?? this.rawExpectedDeliveryDate, // Add this
      billingStatus: billingStatus ?? this.billingStatus,
      deliveryStatus: deliveryStatus ?? this.deliveryStatus,
      isCompleted: isCompleted ?? this.isCompleted,
      isDelivered: isDelivered ?? this.isDelivered,
      items: items != null
          ? List<LaundryItemModel>.unmodifiable(items)
          : this.items,
      contactNo: contactNo,
    );
  }
}
