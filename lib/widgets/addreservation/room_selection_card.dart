import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../core/utils/helpers.dart';
import '../../models/addon/addon_model.dart';
import '../../models/room_availability/room_availability_model.dart'
    hide AddonTax;
import '../../models/shared/room_selection_model.dart';

class RoomSelectionBottomSheet extends StatefulWidget {
  final RoomSelection currentRoom;
  final int? selectedRoomTypeId;
  final int? branchId;
  final Function(Map<String, dynamic>)? onSelectionComplete;
  final Set<String>? excludedRoomNumbers;
  final RoomAvailabilityResponse? roomAvailabilityData;

  const RoomSelectionBottomSheet({
    Key? key,
    required this.currentRoom,
    this.selectedRoomTypeId,
    this.branchId,
    this.onSelectionComplete,
    this.excludedRoomNumbers,
    this.roomAvailabilityData,
  }) : super(key: key);

  @override
  State<RoomSelectionBottomSheet> createState() =>
      _RoomSelectionBottomSheetState();
}

class _RoomSelectionBottomSheetState extends State<RoomSelectionBottomSheet>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  int adults = 0;
  int children = 0;
  String? selectedRoom;
  AddonModel? selectedAddon;
  int? roomId;
  int? _maxAdults;
  int? _maxChildren;
  String? _selectedRoomTypeName;
  double _contentHeight = 280.h;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      setState(() {});
    });

    // Initialize with current room data
    adults = widget.currentRoom.adults;
    children = widget.currentRoom.children;
    selectedRoom = widget.currentRoom.roomNumber;
    roomId = widget.currentRoom.roomId;

    // Set initial max limits based on selected room
    _updateMaxLimits();

    // Set the selected addon from current room data immediately
    if (widget.currentRoom.selectedAddons.isNotEmpty) {
      selectedAddon = widget.currentRoom.selectedAddons.first;
    }

    // Initial setup after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateContentHeight();
      _restoreSelectedAddon(); // Restore using local data
      _tabController.addListener(_onTabChanged);
    });
  }

  // ✅ NEW HELPER: Get Addons directly from RoomAvailabilityData
  List<AddonModel> _getAvailableAddons() {
    if (widget.roomAvailabilityData == null ||
        widget.selectedRoomTypeId == null) {
      return [];
    }
    try {
      // Find the room type in the availability data
      final roomType = widget.roomAvailabilityData!.availableCount.firstWhere(
        (rt) => rt.roomTypeId == widget.selectedRoomTypeId,
        orElse: () => throw Exception("Room type not found"),
      );

      // Map RoomTypeAddon (from availability) to AddonModel (for selection)
      return roomType.addon.map((roomAddon) {
        return AddonModel(
          addOnId: roomAddon.addOnId,
          addOnName: roomAddon.addOnName,
          description: roomAddon.description,
          price: roomAddon.price,
          totalPrice: roomAddon.totalPrice,
          // Map taxes so they are available if needed
          tax: roomAddon.tax
              .map(
                (t) => AddonTax(
                  taxId: t.taxId,
                  taxName: t.taxName,
                  taxPercentage: t.taxPercentage,
                ),
              )
              .toList(),
        );
      }).toList();
    } catch (e) {
      debugPrint('Error fetching addons from availability data: $e');
      return [];
    }
  }

  void _restoreSelectedAddon() {
    if (widget.currentRoom.selectedAddons.isNotEmpty &&
        _selectedRoomTypeName != null) {
      // ✅ Use local data source instead of provider
      final availableAddons = _getAvailableAddons();

      if (widget.currentRoom.selectedAddons.isNotEmpty) {
        final previouslySelectedAddon = widget.currentRoom.selectedAddons.first;

        // Try to find the same addon in available addons by ID
        final matchingAddon = availableAddons.firstWhere(
          (addon) => addon.addOnId == previouslySelectedAddon.addOnId,
          orElse: () => previouslySelectedAddon,
        );

        if (mounted) {
          setState(() {
            selectedAddon = matchingAddon;
          });
          debugPrint('✅ Restored selected addon: ${selectedAddon?.addOnName}');
        }
      }
    }
  }

  void _updateMaxLimits() {
    if (selectedRoom != null && widget.selectedRoomTypeId != null) {
      if (widget.roomAvailabilityData == null) {
        debugPrint('❌ No availability data for max limits');
        return;
      }

      final availableRoomType = widget.roomAvailabilityData!.availableCount
          .firstWhere(
            (roomType) => roomType.roomTypeId == widget.selectedRoomTypeId,
          );

      final selectedRoomData = availableRoomType.roomDetails.firstWhere(
        (room) => room.roomNo == selectedRoom,
      );

      _maxAdults = availableRoomType.adultCount;
      _maxChildren = availableRoomType.childCount;
      _selectedRoomTypeName = availableRoomType.roomTypeName;

      roomId = selectedRoomData.roomId;
    }
  }

  List<String> _getAvailableRoomNumbers() {
    if (widget.selectedRoomTypeId == null ||
        widget.roomAvailabilityData == null) {
      return [];
    }

    final availableRoomType = widget.roomAvailabilityData!.availableCount
        .firstWhere(
          (roomType) => roomType.roomTypeId == widget.selectedRoomTypeId,
          orElse: () => throw Exception("Room type not found"),
        );

    final availableRooms = availableRoomType.roomDetails.where((room) {
      if (widget.excludedRoomNumbers?.contains(room.roomNo) == true) {
        return false;
      }
      final roomStatus = room.roomStatus?.toLowerCase().trim() ?? '';
      // Show Clean AND Dirty, exclude Occupied and Maintenance
      return (roomStatus == "clean" ||
              roomStatus == "clean " ||
              roomStatus == "dirty") &&
          roomStatus != "occupied" &&
          roomStatus != "maintenance";
    }).toList();

    return availableRooms.map((room) => room.roomNo).toList();
  }

  void _updateContentHeight() {
    if (_tabController.index == 1) {
      // Add-ons tab - ✅ Use local data source
      final availableAddons = _getAvailableAddons();
      final addonsCount = availableAddons.length;
      final addonsHeight = (addonsCount * 75.h) + 60.h;
      final newHeight = addonsHeight > 280.h ? addonsHeight : 280.h;

      if (mounted) setState(() => _contentHeight = newHeight);
      return;
    }

    // Room & Count tab
    final roomNumbers = _getAvailableRoomNumbers();
    if (roomNumbers.isEmpty) {
      setState(() => _contentHeight = 280.h);
      return;
    }

    final rowCount = (roomNumbers.length / 5).ceil();
    final roomGridHeight = (rowCount * 36.h) + ((rowCount - 1) * 8.h);
    final baseTabHeight = 150.h;
    final newHeight = baseTabHeight + roomGridHeight;

    if (mounted) setState(() => _contentHeight = newHeight);
  }

  void _onTabChanged() {
    if (_tabController.index == 1) {
      // ✅ Use local data source
      final availableAddons = _getAvailableAddons();
      final addonsCount = availableAddons.length;
      final addonsHeight = (addonsCount * 75.h) + 60.h;
      if (mounted) {
        setState(
          () => _contentHeight = addonsHeight > 280.h ? addonsHeight : 280.h,
        );
      }
    } else {
      _updateContentHeight();
    }
  }

  @override
  Widget build(BuildContext context) {
    // NOTE: Removed AddonProvider from here as it's no longer needed for fetching
    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                width: double.infinity,
                padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 2.h),
                decoration: BoxDecoration(
                  color: const Color(0xFFDEE7D6),
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(16.r),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 36.w,
                          height: 20.w,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Image.asset(
                            'assets/images/room.png',
                            width: isTablet ? 15.sp : 13.sp,
                            height: isTablet ? 15.sp : 13.sp,
                            color: Color(0xFF1FA155),
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          "Room Selection",
                          style: FontUtils.boldText.copyWith(
                            fontSize: isTablet ? 8.sp : 13.sp,
                          ),
                        ),
                      ],
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: isTablet ? 18.w : 30.w,
                        height: isTablet ? 18.w : 30.w,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8.sp),
                          color: Colors.white,
                          shape: BoxShape.rectangle,
                        ),
                        child: Icon(
                          Icons.close,
                          color: Colors.teal,
                          size: isTablet ? 18 : 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Tab bar
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 0.w),
                child: Container(
                  decoration: BoxDecoration(color: const Color(0xFFDEE7D6)),
                  child: TabBar(
                    isScrollable: true,
                    dividerColor: Colors.transparent,
                    controller: _tabController,
                    indicatorSize: TabBarIndicatorSize.tab,
                    indicator: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(5.r),
                        topRight: Radius.circular(5.r),
                      ),
                    ),
                    labelColor: Colors.black,
                    unselectedLabelColor: Colors.grey,
                    labelStyle: FontUtils.boldText.copyWith(
                      fontSize: isTablet ? 6.sp : 11.sp,
                    ),
                    unselectedLabelStyle: FontUtils.regularText.copyWith(
                      fontSize: isTablet ? 8.sp : 12.sp,
                    ),
                    tabAlignment: TabAlignment.start,
                    tabs: const [
                      Tab(text: "Room & Count"),
                      Tab(text: "Add-Ons"),
                    ],
                  ),
                ),
              ),

              AnimatedSize(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                child: _tabController.index == 1
                    ? _buildAddOnsTab() // Removed provider argument
                    : SizedBox(
                        height: _contentHeight,
                        child: TabBarView(
                          controller: _tabController,
                          physics: const NeverScrollableScrollPhysics(),
                          children: [_buildRoomCountTab(), Container()],
                        ),
                      ),
              ),

              if (_showValidationError())
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
                  child: Text(
                    'Maximum allowed: $_maxAdults adults, $_maxChildren children',
                    style: TextStyle(
                      color: Colors.red,
                      fontSize: isTablet ? 6.sp : 12.sp,
                    ),
                  ),
                ),

              // Add Selection button
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 20.h),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _canSubmit()
                        ? () {
                            final selection = {
                              "room": selectedRoom,
                              "roomId": roomId,
                              "adults": adults,
                              "children": children,
                              "addons": selectedAddon != null
                                  ? [selectedAddon!]
                                  : <AddonModel>[],
                            };

                            if (widget.onSelectionComplete != null) {
                              widget.onSelectionComplete!(selection);
                            } else {
                              Navigator.of(context).pop(selection);
                            }
                          }
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _canSubmit()
                          ? const Color(0xFF75985E)
                          : const Color(0xFF75985E).withOpacity(0.5),
                      padding: EdgeInsets.symmetric(vertical: 10.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      selectedRoom != null
                          ? "Update Selection"
                          : "Add Selection",
                      style: FontUtils.boldText.copyWith(
                        color: Colors.white,
                        fontSize: isTablet ? 8.sp : 13.sp,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRoomCountTab() {
    final isTablet = ScreenUtil().screenWidth > 600;
    final roomNumbers = _getAvailableRoomNumbers();

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Room Number label + currently selected
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Room Number",
                style: FontUtils.regularText.copyWith(
                  fontSize: isTablet ? 8.sp : 14.sp,
                ),
              ),
              Text(
                selectedRoom ?? "Select a room",
                style: FontUtils.boldText.copyWith(
                  fontSize: isTablet ? 8.sp : 14.sp,
                  color: selectedRoom != null ? Colors.black87 : Colors.grey,
                ),
              ),
            ],
          ),

          SizedBox(height: 12.h),

          if (roomNumbers.isEmpty)
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.hotel_outlined, size: 40.sp, color: Colors.grey),
                    SizedBox(height: 8.h),
                    Text(
                      "No rooms available",
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 14.sp,
                        color: Colors.grey,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      "All rooms are currently occupied or being cleaned",
                      style: TextStyle(
                        fontSize: isTablet ? 6.sp : 12.sp,
                        color: Colors.grey,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          else
            Expanded(
              child: SingleChildScrollView(
                child: Wrap(
                  spacing: 8.w,
                  runSpacing: 8.h,
                  children: roomNumbers.map((room) {
                    final isSelected = selectedRoom == room;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedRoom = room;
                          _updateMaxLimits();
                          _updateContentHeight();
                          adults = 0;
                          children = 0;
                        });
                      },
                      child: Container(
                        width: (ScreenUtil().screenWidth - 56.w) / 5,
                        padding: EdgeInsets.symmetric(vertical: 6.h),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isSelected ? Color(0xFF34AA65) : Colors.white,
                          borderRadius: BorderRadius.circular(5.r),
                          border: Border.all(
                            color: isSelected
                                ? Color(0xFFEBFAE2)
                                : Colors.grey.shade300,
                          ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 2,
                                    offset: Offset(0, 1),
                                  ),
                                ]
                              : null,
                        ),
                        child: Text(
                          room,
                          style: FontUtils.boldText.copyWith(
                            fontSize: isTablet ? 8.sp : 10.sp,
                            color: isSelected ? Colors.white : Colors.black87,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),

          SizedBox(height: 16.h),

          // Adult row
          _buildCounterRow("Adult", adults, _maxAdults ?? 0, (val) {
            setState(() => adults = val);
          }),

          SizedBox(height: 14.h),

          // Children row
          _buildCounterRow("Children", children, _maxChildren ?? 0, (val) {
            setState(() => children = val);
          }),
        ],
      ),
    );
  }

  Widget _buildCounterRow(
    String label,
    int value,
    int maxLimit,
    void Function(int) onChanged,
  ) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            if (label == 'Adult') ...[
              Image.asset(
                'assets/images/persons.png',
                width: isTablet ? 15.sp : 18.sp,
                height: isTablet ? 15.sp : 18.sp,
              ),
              SizedBox(width: 8.w),
            ],
            if (label == 'Children') ...[
              Image.asset(
                'assets/images/baby_image.png',
                width: isTablet ? 15.sp : 18.sp,
                height: isTablet ? 15.sp : 18.sp,
              ),
              SizedBox(width: 8.w),
            ],
            Text(
              label,
              style: FontUtils.regularText.copyWith(
                fontSize: isTablet ? 8.sp : 14.sp,
              ),
            ),
          ],
        ),
        Row(
          children: [
            _counterButton("−", () {
              if (value > 0) onChanged(value - 1);
            }, true),
            Container(
              width: isTablet ? 20.w : 40.w,
              height: isTablet ? 25.h : 25.h,
              margin: EdgeInsets.symmetric(horizontal: isTablet ? 4.w : 8.w),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.teal),
                borderRadius: BorderRadius.circular(4.r),
                color: Colors.white,
              ),
              child: Text(
                value.toString().padLeft(2, '0'),
                style: FontUtils.boldText.copyWith(
                  fontSize: isTablet ? 8.sp : 12.sp,
                ),
              ),
            ),
            _counterButton("+", () {
              if (value < maxLimit) onChanged(value + 1);
            }, value < maxLimit),
          ],
        ),
      ],
    );
  }

  Widget _counterButton(String text, VoidCallback onTap, bool enabled) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: isTablet ? 20.w : 40.w,
        height: isTablet ? 25.h : 25.h,
        alignment: Alignment.center,
        margin: EdgeInsets.symmetric(horizontal: 4.w),
        decoration: BoxDecoration(
          border: Border.all(color: enabled ? Colors.teal : Colors.grey),
          borderRadius: BorderRadius.circular(4.r),
          color: Colors.white,
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: isTablet ? 12.sp : 18.sp,
            color: Colors.black,
          ),
        ),
      ),
    );
  }

  // ✅ UPDATED: Now uses local data instead of Provider
  Widget _buildAddOnsTab() {
    final isTablet = ScreenUtil().screenWidth > 600;
    final availableAddons = _getAvailableAddons();

    return SingleChildScrollView(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: const Color(0xFF808D89),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(8.r),
                  topRight: Radius.circular(8.r),
                ),
              ),
              child: Row(
                children: [
                  Image.asset(
                    'assets/images/room.png',
                    width: isTablet ? 15.sp : 18.sp,
                    height: isTablet ? 15.sp : 18.sp,
                    color: Colors.white,
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    _selectedRoomTypeName ?? "Add-Ons",
                    style: FontUtils.boldText.copyWith(
                      color: Colors.white,
                      fontSize: isTablet ? 8.sp : 14.sp,
                    ),
                  ),
                ],
              ),
            ),

            if (availableAddons.isEmpty)
              Padding(
                padding: EdgeInsets.all(16.w),
                child: Center(
                  child: Text(
                    _selectedRoomTypeName == null
                        ? 'Please select a room first'
                        : 'No addons available for $_selectedRoomTypeName',
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 12.sp,
                      color: Colors.grey,
                    ),
                  ),
                ),
              )
            else
              Column(
                children: availableAddons.map((addon) {
                  final isSelected = selectedAddon?.addOnId == addon.addOnId;
                  return Column(
                    children: [
                      InkWell(
                        onTap: () {
                          setState(() {
                            selectedAddon = isSelected ? null : addon;
                          });
                        },
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 12.h,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      addon.addOnName ?? '',
                                      style: FontUtils.boldText.copyWith(
                                        fontSize: isTablet ? 8.sp : 12.sp,
                                      ),
                                    ),
                                    if ((addon.description ?? '').isNotEmpty)
                                      Padding(
                                        padding: EdgeInsets.only(top: 4.h),
                                        child: Text(
                                          addon.description!,
                                          style: FontUtils.regularText.copyWith(
                                            fontSize: isTablet ? 6.sp : 10.sp,
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                      ),
                                    if (isSelected)
                                      Padding(
                                        padding: EdgeInsets.only(top: 4.h),
                                        child: Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 8.w,
                                            vertical: 3.h,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(0x1A2EB590),
                                            borderRadius: BorderRadius.circular(
                                              4.r,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Image.asset(
                                                "assets/images/checks.png",
                                                width: isTablet ? 10.sp : 12.sp,
                                              ),
                                              SizedBox(width: 4.w),
                                              Text(
                                                "Selected",
                                                style: TextStyle(
                                                  fontSize: isTablet
                                                      ? 6.sp
                                                      : 10.sp,
                                                  color: const Color(
                                                    0xFF2EB590,
                                                  ),
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    "₹${addon.totalPrice!.toStringAsFixed(2)}",
                                    style: FontUtils.boldText.copyWith(
                                      fontSize: isTablet ? 8.sp : 12.sp,
                                      color: const Color(0xFF34AA65),
                                    ),
                                  ),
                                  if (addon.tax != null &&
                                      addon.tax!.isNotEmpty)
                                    Padding(
                                      padding: EdgeInsets.only(top: 2.h),
                                      child: Text(
                                        "incl. taxes",
                                        style: TextStyle(
                                          fontSize: isTablet ? 6.sp : 10.sp,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      Divider(height: 1, color: Colors.grey.shade200),
                    ],
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }

  bool _showValidationError() {
    return selectedRoom != null &&
        (adults > (_maxAdults ?? 0) || children > (_maxChildren ?? 0));
  }

  bool _canSubmit() {
    return selectedRoom != null &&
        adults > 0 &&
        children >= 0 &&
        adults <= (_maxAdults ?? 0) &&
        children <= (_maxChildren ?? 0);
  }
}

Future<Map<String, dynamic>?> showRoomSelectionBottomSheet(
  BuildContext context,
  RoomSelection currentSelection, {
  required int? selectedRoomTypeId,
  required int? branchId,
  required Set<String> excludedRoomNumbers,
  required List<RoomDetail> availableRooms,
  required List<Addon> availableAddons,
  required RoomAvailabilityResponse roomAvailabilityData,
}) {
  return showModalBottomSheet<Map<String, dynamic>>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    isDismissible: true,
    enableDrag: true,
    builder: (context) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: RoomSelectionBottomSheet(
        currentRoom: currentSelection,
        selectedRoomTypeId: selectedRoomTypeId,
        branchId: branchId,
        excludedRoomNumbers: excludedRoomNumbers,
        roomAvailabilityData: roomAvailabilityData,
        onSelectionComplete: (selection) {
          Navigator.of(context).pop(selection);
        },
      ),
    ),
  );
}
