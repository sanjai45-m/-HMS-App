class UpdatePendingAmountModel {
  final int bookingRoomMapId;
  final double amount;
  final double paidWithProperty;

  UpdatePendingAmountModel({
    required this.bookingRoomMapId,
    required this.amount,
    required this.paidWithProperty,
  });

  Map<String, dynamic> toJson() => {
    'bookingRoomMapId': bookingRoomMapId,
    'amount': amount,
    'paidWithProperty': paidWithProperty,
  };
}

