import '../addon/addon_model.dart';

class RoomSelection {
  String? roomNumber;
  int? roomId;
  int adults;
  int children;
  int extra;
  List<AddonModel>
  selectedAddons;

  RoomSelection({
    this.roomNumber,
    this.roomId,

    required this.adults,
    required this.children,
    required this.extra,
    required this.selectedAddons,
  });

  RoomSelection copyWith({
    String? roomNumber,
    int? roomId,
    int? adults,
    int? children,
    int? extra,
    List<AddonModel>? selectedAddons,
  }) {
    return RoomSelection(
      roomNumber: roomNumber ?? this.roomNumber,
      roomId: roomId ?? this.roomId,
      adults: adults ?? this.adults,
      children: children ?? this.children,
      extra: extra ?? this.extra,
      selectedAddons: selectedAddons ?? this.selectedAddons,
    );
  }

  // Helper method to calculate total addon amount
  double get totalAddonAmount {
    return selectedAddons.fold(
      0.0,
      (sum, addon) => sum + (addon.totalPrice ?? 0.0),
    );
  }

  bool get isAssigned => roomNumber != null && roomNumber!.isNotEmpty;
}
