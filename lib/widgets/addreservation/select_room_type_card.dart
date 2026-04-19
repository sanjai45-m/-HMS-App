import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../core/utils/constant.dart';
import '../../models/shared/room_selection_model.dart';
import '../../views/addreservation/add_reservation_screen.dart';

class SelectRoomTypeCard extends StatelessWidget {
  final RoomType? selectedRoom;
  final List<RoomType> roomTypes;
  final Function(RoomType?) onRoomSelected;
  final List<RoomSelection> rooms;
  final Function(List<RoomSelection>) onRoomsChanged;
  final Function(int) onOpenRoomNumber;
  final VoidCallback onAddRoom;
  final VoidCallback onAddRoomSelectionCard;
  final VoidCallback onRemoveRoomSelectionCard;
  final bool showRemoveButton;
  final bool isLastCard;
  final int cardIndex;
  final List<RoomType>? alreadySelectedRoomTypes;
  final String? roomTypeValidationError;
  final String? roomsListValidationError;
  final bool isPrefilled;
  final bool Function()? validateCheckOutDate;

  const SelectRoomTypeCard({
    super.key,
    required this.selectedRoom,
    required this.roomTypes,
    required this.onRoomSelected,
    required this.rooms,
    required this.onRoomsChanged,
    required this.onOpenRoomNumber,
    required this.onAddRoom,
    required this.onAddRoomSelectionCard,
    required this.onRemoveRoomSelectionCard,
    required this.showRemoveButton,
    required this.isLastCard,
    required this.cardIndex,
    this.alreadySelectedRoomTypes,
    this.roomTypeValidationError,
    this.roomsListValidationError,
    this.isPrefilled = false,
    this.validateCheckOutDate,
  });

  Future<void> _openRoomPicker(BuildContext context) async {
    if (validateCheckOutDate != null && !validateCheckOutDate!()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please select check-out date first before selecting room type.',
          ),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    final selectedRoomTypes = alreadySelectedRoomTypes ?? [];

    final selected = await showRoomTypeBottomSheet(
      context,
      roomTypes: roomTypes,
      alreadySelected: selectedRoomTypes,
      initialSelectedIndex: 0,
    );

    if (selected != null) {
      onRoomSelected(selected);
    }
  }

  void _removeRoom(int index) {
    final newRooms = List<RoomSelection>.from(rooms);
    newRooms.removeAt(index);
    onRoomsChanged(newRooms);
  }

  void _removeAddon(int roomIndex, int addonIndex) {
    final newRooms = List<RoomSelection>.from(rooms);
    if (roomIndex < newRooms.length) {
      newRooms[roomIndex].selectedAddons.removeAt(addonIndex);
      onRoomsChanged(newRooms);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          padding: EdgeInsets.only(right: 16.w, left: 16.w, top: 5.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'ROOM SELECTION ${cardIndex + 1}',
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 12.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (cardIndex == 0)
                    GestureDetector(
                      onTap: onAddRoomSelectionCard,
                      child: Container(
                        width: isTablet ? 90.w : 120.w,
                        padding: EdgeInsets.symmetric(
                          vertical: 6.h,
                          horizontal: 8.w,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF34AA65),
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.add,
                                color: const Color(0xFF34AA65),
                                size: isTablet ? 12.w : 16.w,
                              ),
                            ),
                            SizedBox(width: 6.w),
                            Text(
                              "Room Type",
                              style: TextStyle(
                                fontSize: isTablet ? 7.sp : 10.sp,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              SizedBox(height: 12.h),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(
                    color:
                        (roomTypeValidationError != null ||
                            roomsListValidationError != null)
                        ? Colors.red
                        : Colors.grey[200]!,
                    width:
                        (roomTypeValidationError != null ||
                            roomsListValidationError != null)
                        ? 1.5
                        : 1.0,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () => _openRoomPicker(context),
                      child: Container(
                        height: selectedRoom != null ? 48.h : null,
                        padding: EdgeInsets.symmetric(
                          horizontal: 10.w,
                          vertical: 7.h,
                        ),
                        decoration: BoxDecoration(
                          color: Color(0xFF808D89),
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(8.r),
                            topRight: Radius.circular(8.r),
                          ),
                        ),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: selectedRoom != null
                                  ? MainAxisAlignment.center
                                  : MainAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              SizedBox(width: 35.w),
                                              Text(
                                                selectedRoom?.title ??
                                                    "Select Rooms Type",
                                                style: TextStyle(
                                                  fontSize: isTablet
                                                      ? 8.sp
                                                      : 12.sp,
                                                  color: Colors.white,
                                                  fontWeight:
                                                      selectedRoom == null
                                                      ? FontWeight.w400
                                                      : FontWeight.w800,
                                                ),
                                              ),
                                              SizedBox(width: 8.w),
                                              Icon(
                                                Icons.keyboard_arrow_down_sharp,
                                                color: Colors.white,
                                                size: 16.sp,
                                              ),
                                            ],
                                          ),
                                          // Inside SelectRoomTypeCard build method, update this section:
                                          if (selectedRoom?.apiRoomType !=
                                              null) ...[
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                              children: [
                                                Padding(
                                                  padding: EdgeInsets.only(
                                                    left: 37.w,
                                                  ),
                                                  child: Text(
                                                    "Rate/Day : ₹${selectedRoom!.apiRoomType!.basePrice}",
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize: isTablet
                                                          ? 7.sp
                                                          : 10.sp,
                                                    ),
                                                  ),
                                                ),
                                                if (selectedRoom!
                                                    .apiRoomType!
                                                    .taxes
                                                    .isNotEmpty) ...[
                                                  Text(
                                                    " | ",
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                  Text(
                                                    "Tax : ${selectedRoom!.apiRoomType!.taxes.first.taxPercentage}%",
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize: isTablet
                                                          ? 7.sp
                                                          : 10.sp,
                                                    ),
                                                  ),
                                                ],
                                                // Add discount display here
                                                if (selectedRoom!
                                                            .discountPercentage !=
                                                        null &&
                                                    selectedRoom!
                                                            .discountPercentage! >
                                                        0) ...[
                                                  Text(
                                                    " | ",
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                  Text(
                                                    "Discount : ${selectedRoom!.discountPercentage!.toStringAsFixed(1)}%",
                                                    style: TextStyle(
                                                      color: Colors
                                                          .white, // Light green for discount
                                                      fontSize: isTablet
                                                          ? 7.sp
                                                          : 10.sp,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                    if (showRemoveButton)
                                      GestureDetector(
                                        onTap: onRemoveRoomSelectionCard,
                                        child: Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 4.w,
                                            vertical: 4.h,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.circular(
                                              4.r,
                                            ),
                                          ),
                                          child: Icon(
                                            Icons.close,
                                            color: Color(0xFF808D89),
                                            size: isTablet ? 10.w : 14.w,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                            Positioned(
                              left: 0,
                              top: 0,
                              bottom: 0,
                              child: Center(
                                child: Image.asset(
                                  "assets/images/room.png",
                                  height: 22.h,
                                  width: 22.w,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Rooms list within this card
                    if (rooms.isNotEmpty)
                      Column(
                        children: List.generate(rooms.length, (index) {
                          final room = rooms[index];
                          return GestureDetector(
                            onTap: () => onOpenRoomNumber(index),
                            child: Column(
                              children: [
                                if (index > 0) ...[
                                  SizedBox(height: 2.h),
                                  _dottedSeparator(),
                                  SizedBox(height: 2.h),
                                ],
                                Container(
                                  padding: EdgeInsets.only(
                                    right: 10.w,
                                    left: 10.w,
                                    bottom: 3.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(8.r),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Room Number',
                                            style: TextStyle(
                                              fontSize: isTablet ? 7.sp : 12.sp,
                                              fontWeight: FontWeight.w600,
                                              color: const Color(0xFF434343),
                                            ),
                                          ),
                                          Row(
                                            children: [
                                              Text(
                                                room.roomNumber ??
                                                    "Tap to select",
                                                style: TextStyle(
                                                  fontSize: isTablet
                                                      ? 8.sp
                                                      : 12.sp,
                                                  fontWeight: FontWeight.w500,
                                                  color: room.roomNumber != null
                                                      ? const Color(0xFF000000)
                                                      : const Color(0xFFB7B7B7),
                                                ),
                                              ),
                                              SizedBox(width: 4.w),
                                              const Icon(
                                                Icons.keyboard_arrow_down,
                                                color: Color(0xFFB7B7B7),
                                              ),
                                              SizedBox(width: 2.w),
                                              SizedBox(
                                                width: 30,
                                                child: PopupMenuButton<String>(
                                                  color: Colors.white,
                                                  elevation: 0.1,
                                                  onSelected: (value) {
                                                    if (value == 'remove') {
                                                      _removeRoom(index);
                                                    }
                                                  },
                                                  itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                                                    if (rooms.length > 1)
                                                      PopupMenuItem<String>(
                                                        height: 0,
                                                        padding:
                                                            EdgeInsets.symmetric(
                                                              vertical: 0,
                                                              horizontal: 12.w,
                                                            ),
                                                        value: 'remove',
                                                        child: Row(
                                                          children: [
                                                            Container(
                                                              padding:
                                                                  EdgeInsets.all(
                                                                    4.w,
                                                                  ),
                                                              decoration:
                                                                  BoxDecoration(
                                                                    color: Colors
                                                                        .red[50],
                                                                    borderRadius:
                                                                        BorderRadius.circular(
                                                                          4.r,
                                                                        ),
                                                                  ),
                                                              child: Image.asset(
                                                                'assets/images/delete_icon.png',
                                                                height: isTablet
                                                                    ? 12.sp
                                                                    : 16.sp,
                                                                width: isTablet
                                                                    ? 12.sp
                                                                    : 16.sp,
                                                              ),
                                                            ),
                                                            SizedBox(
                                                              width: 6.w,
                                                            ),
                                                            Text(
                                                              "Remove Room",
                                                              style: TextStyle(
                                                                fontSize:
                                                                    isTablet
                                                                    ? 7.sp
                                                                    : 10.sp,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w500,
                                                                color:
                                                                    Colors.red,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                  ],
                                                  icon: Icon(
                                                    Icons.more_vert,
                                                    size: isTablet
                                                        ? 12.sp
                                                        : 16.sp,
                                                    color: Colors.grey[600],
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: 8.h),
                                      Row(
                                        children: [
                                          Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              Image.asset(
                                                'assets/images/persons.png',
                                                height: isTablet ? 10.w : 14.w,
                                                width: isTablet ? 10.w : 14.w,
                                              ),
                                              SizedBox(width: 4.w),
                                              Text(
                                                "Adult - ${room.adults}",
                                                style: TextStyle(
                                                  fontSize: isTablet
                                                      ? 7.sp
                                                      : 10.sp,
                                                  color: const Color(
                                                    0xFF434343,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(width: 12.w),
                                          Row(
                                            children: [
                                              Image.asset(
                                                'assets/images/baby_image.png',
                                                height: isTablet ? 10.w : 14.w,
                                                width: isTablet ? 10.w : 14.w,
                                              ),
                                              SizedBox(width: 4.w),
                                              Text(
                                                "Children - ${room.children}",
                                                style: TextStyle(
                                                  fontSize: isTablet
                                                      ? 7.sp
                                                      : 10.sp,
                                                  color: const Color(
                                                    0xFF434343,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: 8.h),

                                      // Extra Services (if any)
                                      if (room.selectedAddons.isNotEmpty)
                                        Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 8.w,
                                            vertical: 6.h,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.grey[50],
                                            borderRadius: BorderRadius.circular(
                                              6.r,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      "${room.selectedAddons.first.addOnName}",
                                                      style: TextStyle(
                                                        fontSize: isTablet
                                                            ? 7.sp
                                                            : 10.sp,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ),
                                                    ),
                                                    Text(
                                                      "Additional service charge",
                                                      style: TextStyle(
                                                        fontSize: isTablet
                                                            ? 6.sp
                                                            : 8.sp,
                                                        color: Colors.grey[600],
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Column(
                                                children: [
                                                  Text(
                                                    "${room.selectedAddons.first.price}",
                                                    style: TextStyle(
                                                      fontSize: isTablet
                                                          ? 7.sp
                                                          : 10.sp,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: const Color(
                                                        0xFF00A86B,
                                                      ),
                                                    ),
                                                  ),
                                                  SizedBox(width: 4.w),
                                                  Text(
                                                    "per service",
                                                    style: TextStyle(
                                                      fontSize: isTablet
                                                          ? 6.sp
                                                          : 8.sp,
                                                      color: Colors.grey[600],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              SizedBox(width: 8.w),
                                              GestureDetector(
                                                onTap: () {
                                                  _removeAddon(index, 0);
                                                },
                                                child: Container(
                                                  padding: EdgeInsets.all(4.w),
                                                  decoration: BoxDecoration(
                                                    color: Colors.red[50],
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          4.r,
                                                        ),
                                                  ),
                                                  child: Image.asset(
                                                    'assets/images/delete_icon.png',
                                                    height: isTablet
                                                        ? 12.sp
                                                        : 16.sp,
                                                    width: isTablet
                                                        ? 12.sp
                                                        : 16.sp,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ),

                    // Add Room button within this card, with validation message
                    if (selectedRoom != null)
                      Padding(
                        padding: EdgeInsets.only(
                          left: 16.w,
                          right: 16.w,
                          bottom: 14.h,
                          top: rooms.isNotEmpty ? 8.h : 16.h,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            GestureDetector(
                              onTap: onAddRoom,
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.add_circle,
                                    color: const Color(0xFF2EB590),
                                    size: isTablet ? 10.w : 18.w,
                                  ),
                                  SizedBox(width: 6.w),
                                  Text(
                                    "Add Room",
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 12.sp,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.black,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (roomsListValidationError != null)
                              Padding(
                                padding: EdgeInsets.only(top: 6.h, left: 2.w),
                                child: Text(
                                  roomsListValidationError!,
                                  style: TextStyle(
                                    color: Colors.red[700],
                                    fontSize: isTablet ? 6.sp : 10.sp,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(height: 8.h),
            ],
          ),
        );
      },
    );
  }
}

Widget _dottedSeparator() {
  return SizedBox(
    height: 2.h,
    child: LayoutBuilder(
      builder: (context, constraints) {
        const dashWidth = 8.0;
        const dashSpace = 5.0;
        final count = (constraints.maxWidth / (dashWidth + dashSpace)).floor();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          mainAxisSize: MainAxisSize.max,
          children: List.generate(count, (_) {
            return Container(
              width: dashWidth,
              height: 1.h,
              decoration: BoxDecoration(
                color: const Color(0xFFEDEDED),
                borderRadius: BorderRadius.circular(2.r),
              ),
            );
          }),
        );
      },
    ),
  );
}

Future<RoomType?> showRoomTypeBottomSheet(
  BuildContext context, {
  required List<RoomType> roomTypes,
  required List<RoomType> alreadySelected,
  int initialSelectedIndex = 0,
}) {
  return showModalBottomSheet<RoomType>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      // Filter out already selected room types
      final availableRoomTypes = roomTypes.where((roomType) {
        return !alreadySelected.any((selected) => selected.id == roomType.id);
      }).toList();

      if (availableRoomTypes.isEmpty) {
        Future.delayed(Duration(milliseconds: 100), () {
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop(null);
          }
        });
      }

      return StatefulBuilder(
        builder: (context, setState) {
          final isTablet = ScreenUtil().screenWidth > 600;
          return Container(
            padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 24.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(isTablet ? 20.r : 24.r),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header row
                  Row(
                    children: [
                      Image.asset(
                        'assets/images/room.png',
                        height: isTablet ? 15.w : 22.w,
                        width: isTablet ? 15.w : 22.w,
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Text(
                          availableRoomTypes.isEmpty
                              ? 'No Available Room Types'
                              : 'Select Room Type',
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 13.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        padding: EdgeInsets.zero,
                        constraints: BoxConstraints(),
                        icon: Icon(Icons.close, size: isTablet ? 10.sp : 20.sp),
                        onPressed: () => Navigator.of(context).pop(null),
                      ),
                    ],
                  ),
                  SizedBox(height: 4.h),

                  // List or empty message
                  ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: 500.h),
                    child: availableRoomTypes.isEmpty
                        ? Padding(
                            padding: EdgeInsets.all(20.w),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.hotel_outlined,
                                  size: 40.w,
                                  color: Colors.grey[400],
                                ),
                                SizedBox(height: 12.h),
                                Text(
                                  "All room types have been selected",
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 14.sp,
                                    color: Colors.grey[600],
                                    fontWeight: FontWeight.w500,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                SizedBox(height: 8.h),
                                Text(
                                  "You cannot select the same room type multiple times",
                                  style: TextStyle(
                                    fontSize: isTablet ? 7.sp : 12.sp,
                                    color: Colors.grey[500],
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          )
                        : ListView.separated(
                            shrinkWrap: true,
                            itemCount: availableRoomTypes.length,
                            separatorBuilder: (_, __) => SizedBox(height: 4.h),
                            itemBuilder: (context, index) {
                              final room = availableRoomTypes[index];

                              return GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () {
                                  Navigator.of(context).pop(room);
                                },
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    vertical: 8.h,
                                    horizontal: 14.w,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(8.r),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(
                                          0xFF000000,
                                        ).withOpacity(0.05),
                                        blurRadius: 32,
                                        offset: const Offset(0, 0),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    children: [
                                      // Room thumbnail using RoomImage from RoomAvailabilityResponse
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(
                                          8.r,
                                        ),
                                        child: _buildRoomImage(room, isTablet),
                                      ),
                                      SizedBox(width: 14.w),

                                      // title + subtitle
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Text(
                                                  room.title,
                                                  style: TextStyle(
                                                    fontSize: isTablet
                                                        ? 8.sp
                                                        : 12.sp,
                                                    fontWeight: FontWeight.w600,
                                                    color: const Color(
                                                      0xFF3B3B3B,
                                                    ),
                                                  ),
                                                ),
                                                Text(
                                                  "₹${room.apiRoomType?.basePrice ?? 0}",
                                                  style: TextStyle(
                                                    fontSize: isTablet
                                                        ? 8.sp
                                                        : 14.sp,
                                                    fontWeight: FontWeight.w600,
                                                    color: const Color(
                                                      0xFF14BA6D,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            SizedBox(height: 6.h),
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Flexible(
                                                  child: Text(
                                                    room.subtitle.padRight(30),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontSize: isTablet
                                                          ? 8.sp
                                                          : 10.sp,
                                                      color: const Color(
                                                        0xFF9B9B9B,
                                                      ),
                                                      fontWeight:
                                                          FontWeight.w400,
                                                    ),
                                                    softWrap: false,
                                                  ),
                                                ),
                                                Text(
                                                  "Base Price",
                                                  style: TextStyle(
                                                    fontSize: isTablet
                                                        ? 8.sp
                                                        : 10.sp,
                                                    fontWeight: FontWeight.w600,
                                                    color: const Color(
                                                      0xFF667085,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

// Helper method to build room image from RoomAvailabilityResponse
Widget _buildRoomImage(RoomType room, bool isTablet) {
  // Check if we have images from RoomAvailabilityResponse
  if (room.apiRoomType?.images != null && room.apiRoomType!.images.isNotEmpty) {
    final roomImage = room.apiRoomType!.images.first;
    final imageUrl = "${BaseUrl.imageUrl}${roomImage.imagePath}";
    print("Image URL: $imageUrl");

    return Image.network(
      imageUrl,
      width: 40.w,
      height: 30.h,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => _buildFallbackImage(isTablet),
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Container(
          width: 40.w,
          height: 30.h,
          color: Colors.grey[200],
          child: Center(
            child: CircularProgressIndicator(
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded /
                        loadingProgress.expectedTotalBytes!
                  : null,
            ),
          ),
        );
      },
    );
  }

  // Fallback to the original imageAsset if available
  if (room.imageAsset.isNotEmpty && room.imageAsset.startsWith('http')) {
    return Image.network(
      room.imageAsset,
      width: 40.w,
      height: 30.h,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => _buildFallbackImage(isTablet),
    );
  }

  // Final fallback
  return _buildFallbackImage(isTablet);
}

// Fallback image widget
Widget _buildFallbackImage(bool isTablet) {
  return Container(
    width: 40.w,
    height: 30.h,
    color: Colors.grey[200],
    child: Icon(
      Icons.hotel_outlined,
      color: Colors.grey[400],
      size: isTablet ? 12.w : 16.w,
    ),
  );
}
