import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../../core/services/toaster_message/toast_service.dart';
import '../../../core/utils/constant.dart';
import '../../../models/stay_view/check_availablity_bybranch_model.dart';
import '../../../models/stay_view/confirm_room_transfer_request_model.dart';
import '../../../providers/stay_view/check_availablity_bybranch_provider.dart';
import '../../../providers/stay_view/confirm_room_transfer_provider.dart';
import '../../../providers/stay_view/stay_view_provider.dart';
import '../../../widgets/new_label_fields.dart';

class StayViewRoomTransferPage extends StatefulWidget {
  final int branchId;
  final DateTime checkInDate;
  final DateTime checkOutDate;
  final String roomNumber;
  final String roomTypeName;
  final double roomPrice;
  final int bookRoomMapId;
  final int noOfDays;
  final bool isOtaBooking;

  const StayViewRoomTransferPage({
    super.key,
    required this.branchId,
    required this.checkInDate,
    required this.checkOutDate,
    required this.roomNumber,
    required this.roomTypeName,
    required this.roomPrice,
    required this.bookRoomMapId,
    required this.noOfDays,
    required this.isOtaBooking,
  });

  @override
  State<StayViewRoomTransferPage> createState() =>
      _StayViewRoomTransferPageState();
}

class _StayViewRoomTransferPageState extends State<StayViewRoomTransferPage> {
  AvailableByBranchRoomType? _selectedRoomType;
  String? _selectedReason;
  int _selectedBillingOption = 1;
  AvailableByBranchRoomDetail? _selectedRoom;
  final TextEditingController _otherReasonController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final now = DateTime.now();
      final effectiveCheckInDate = DateTime(
        widget.checkInDate.year,
        widget.checkInDate.month,
        widget.checkInDate.day, now.hour, now.minute,);
      context.read<CheckAvailablityBybranchProvider>().checkAvailabilityByBranch(
        effectiveCheckInDate,
        widget.checkOutDate,
        context: context,
      );
    });
  }

  @override
  void dispose() {
    _otherReasonController.dispose();
    super.dispose();
  }

  double get _effectiveCurrentNightPrice {
    if (widget.isOtaBooking && widget.noOfDays > 0) {
      return widget.roomPrice / widget.noOfDays;
    }
    return widget.roomPrice;
  }


  @override
  Widget build(BuildContext context) {
    const pageBg = Color(0xFFF6F6F6);
    const headerGreen = Color(0xFFD6EFE0);

    final checkAvailProvider = context.watch<CheckAvailablityBybranchProvider>();
    final isLoading = checkAvailProvider.isLoading;
    final allRoomTypes = checkAvailProvider.availabilityData?.availableCount ?? [];
    // final roomTypes = allRoomTypes
    //     .where((r) => (r.basePrice ?? 0) >= widget.roomPrice)
    //     .toList();
    final roomTypes = allRoomTypes;
    final cleanRooms = _selectedRoomType == null
        ? []
        : _selectedRoomType!.roomDetails.where((r) {
            final normalized = r.roomStatus.replaceAll(" ", "").toLowerCase();
            final isClean = normalized == 'clean';
            return isClean;
          }).toList();

    return ResponsiveBuilder(
      builder: (context, sizing) {
        final bool isTablet = ScreenUtil().screenWidth > 600;
        return Scaffold(
          backgroundColor: pageBg,
          bottomNavigationBar: Container(
            padding: EdgeInsets.symmetric(
              vertical: isTablet ? 6.h : 10.h,
              horizontal: 20.w,
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Color(0x12000000),
                  offset: Offset(0, -2),
                  blurRadius: 8,
                ),
              ],
            ),
            child: ElevatedButton(
              onPressed: () async {
                if (_selectedRoomType == null) {
                  ToastService.showError(context, "Please select a room type");
                  return;
                }
                if (_selectedRoom == null) {
                  ToastService.showError(context, "Please select a room ");
                  return;
                }

                final didSucceed = await showDialog<bool>(
                  context: context,
                  barrierDismissible: false,
                  builder: (dialogContext) {
                    bool isProcessing = false;
                    return StatefulBuilder(

                      builder: (context, setState) {
                        final newRate = (_selectedRoomType?.totalAmount ?? 0);
                        final baseRate = (_selectedRoomType?.basePrice ?? 0);
                        final roomCharge = baseRate;
                        final billingText = _selectedBillingOption == 1
                            ? "The current rate of ₹${_effectiveCurrentNightPrice.toStringAsFixed(2)}/night will be kept (no change)."
                            : "The new rate is ₹${newRate.toStringAsFixed(2)}/night";
                        final taxes = _selectedRoomType?.taxDetails ?? [];
                        final taxPercentages = taxes
                            .map((t) => t.taxPercentage.toStringAsFixed(0))
                            .join(' + ');
                        final totalTaxPercent = taxes.fold<double>(
                          0.0,
                          (sum, t) => sum + t.taxPercentage,
                        );
                        final totalTaxAmount = taxes.fold<double>(
                          0.0,
                          (sum, t) => sum + t.amount,
                        );
                        final bool isTablet = ScreenUtil().screenWidth > 600;

                        return Dialog(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                          backgroundColor: Colors.white,
                          insetPadding: EdgeInsets.symmetric(
                            horizontal: 30.w,
                            vertical: 2.h,
                          ),
                          child: SizedBox(
                            width: MediaQuery.of(context).size.width * 0.95,
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 18.w,
                                vertical: 14.h,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Confirm Room Move & Billing Update?",
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 13.sp,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xff101828),
                                    ),
                                  ),
                                  SizedBox(height: 3.h),
                                  Text(
                                    "Are you sure you want to move the guest from Room ${widget.roomNumber} (${widget.roomTypeName}) to Room ${_selectedRoom?.roomNo ?? '-'} (${_selectedRoomType?.roomTypeName ?? 'Selected Room'})?",
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 13.sp,
                                      color: Color(0xff4B5563),
                                      height: 1.4,
                                    ),
                                  ),
                                  SizedBox(height: 10.h),
                                  Text(
                                    "Billing:",
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 13.sp,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xff101828),
                                    ),
                                  ),
                                  SizedBox(height: 3.h),
                                  Text(
                                    billingText,
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 13.sp,
                                      color: Color(0xff4B5563),
                                    ),
                                  ),
                                  SizedBox(height: 1.h),
                                  if (_selectedBillingOption == 2)
                                    if (taxes.isEmpty)
                                      Text(
                                        "(Room Charge: ₹${roomCharge.toStringAsFixed(2)} + No Taxes)",
                                        style: TextStyle(
                                          fontSize: isTablet ? 8.sp : 12.sp,
                                          color: Color(0xFF75985E),
                                        ),
                                      )
                                    else
                                      Text(
                                        "(Room Charge: ₹${roomCharge.toStringAsFixed(2)} + Taxes @ ${taxPercentages.isNotEmpty ? taxPercentages : totalTaxPercent.toStringAsFixed(0)}%: ₹${totalTaxAmount.toStringAsFixed(2)})",
                                        style: TextStyle(
                                          fontSize: isTablet ? 8.sp : 12.sp,
                                          color: Color(0xFF75985E),
                                        ),
                                      ),
                                  SizedBox(height: 10.h),
                                  Text(
                                    "Old Room Status:",
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xff101828),
                                    ),
                                  ),
                                  SizedBox(height: 2.h),
                                  Text(
                                    "Room ${widget.roomNumber} will automatically be marked as 'Maintenance'.",
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 13.sp,
                                      color: Color(0xff4B5563),
                                    ),
                                  ),
                                  SizedBox(height: 10.h),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      ElevatedButton(
                                        onPressed: isProcessing
                                            ? null
                                            : () => Navigator.of(
                                                dialogContext,
                                              ).pop(false),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(
                                            0xFFE4E4E4,
                                          ),
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 14.w,
                                            vertical: 8.h,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              6.r,
                                            ),
                                          ),
                                          elevation: 0,
                                        ),
                                        child: Text(
                                          "Cancel",
                                          style: TextStyle(
                                            fontSize: isTablet ? 8.sp : 13.sp,
                                            color: Colors.black,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 8.w),
                                      ElevatedButton(
                                        onPressed: isProcessing
                                            ? null
                                            : () async {
                                                setState(() {
                                                  isProcessing = true;
                                                });

                                                final confirmProvider =
                                                    Provider.of<
                                                      ConfirmRoomTransferProvider
                                                    >(context, listen: false);
                                                final taxesPayload =
                                                    (_selectedRoomType
                                                                ?.taxDetails ??
                                                            [])
                                                        .map(
                                                          (
                                                            t,
                                                          ) => RoomTransferTax(
                                                            taxId: t.taxId ?? 0,
                                                            taxName:
                                                                t.taxName ?? '',
                                                            taxPercentage:
                                                                t.taxPercentage,
                                                            taxAmount: t.amount,
                                                          ),
                                                        )
                                                        .toList();

                                                final request = RoomTransferRequestModel(
                                                  action: "exchange",
                                                  roomActionDetails: [
                                                    RoomTransferDetails(
                                                      roomNo: _selectedRoom!.roomNo ,
                                                      bookRoomMapId: widget.bookRoomMapId,
                                                      roomTypeId: _selectedRoomType?.roomTypeId ?? 0,
                                                      roomId: _selectedRoom?.roomId ?? 0,
                                                      checkOutDate: widget.checkOutDate.toIso8601String(),
                                                      description: _selectedReason == 'Other'
                                                          ? _otherReasonController.text.trim() : (_selectedReason ?? 'N/A'),
                                                      basePrice: _selectedBillingOption == 1
                                                          ? _effectiveCurrentNightPrice
                                                          : (_selectedRoomType?.basePrice ?? 0.0),
                                                      roomTaxDetails: taxesPayload,
                                                      additionalPrice: _selectedBillingOption == 1
                                                          ? 0.0
                                                          : max(
                                                        0.0,
                                                        (_selectedRoomType?.basePrice ?? 0.0) - _effectiveCurrentNightPrice,
                                                      ),

                                                    ),
                                                  ],
                                                );

                                                final success = await confirmProvider.confirmRoomTransfer(request,);
                                                if (success) {
                                                  Navigator.of(dialogContext).pop(true);
                                                } else {
                                                  setState(() {
                                                    isProcessing = false;
                                                  });
                                                  ToastService.showError(context, confirmProvider.errorMessage ?? "Failed to transfer room.",);
                                                }
                                              },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(
                                            0xFF75985E,
                                          ),
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 16.w,
                                            vertical: 8.h,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              6.r,
                                            ),
                                          ),
                                          elevation: 0,
                                        ),
                                        child: SizedBox(
                                          height: 20.h,
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              if (isProcessing) ...[
                                                SizedBox(
                                                  width: 16.w,
                                                  height: 16.w,
                                                  child: CircularProgressIndicator(
                                                    strokeWidth: 2,
                                                    valueColor:
                                                        AlwaysStoppedAnimation<
                                                          Color
                                                        >(Colors.white),
                                                  ),
                                                ),
                                                SizedBox(width: 8.w),
                                              ],
                                              Text(
                                                isProcessing
                                                    ? "Processing..."
                                                    : "Confirm Move",
                                                style: TextStyle(
                                                  fontSize: isTablet
                                                      ? 7.sp
                                                      : 13.sp,
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                );

                if (didSucceed == true) {
                  final stayProvider = Provider.of<StayViewProvider>(
                    context,
                    listen: false,
                  );
                  await stayProvider.fetchStayView();
                  if (mounted) {
                    Navigator.of(context).pop();
                  }
                    Navigator.of(context).pop();
                  ToastService.showSuccess(
                    context,
                    "Room Transferred Successfully.",
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xff75985E),
                minimumSize: Size(double.infinity, isTablet ? 28.h : 36.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
              child: Text(
                'Confirm Move',
                style: TextStyle(
                  fontSize: isTablet ? 7.sp : 12.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          appBar: PreferredSize(
            preferredSize: Size.fromHeight(120.h),
            child: Container(
              decoration: const BoxDecoration(color: headerGreen),
              padding: EdgeInsets.only(top: 48.h, left: 12.w, right: 12.w),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Image.asset(
                      'assets/images/black_back_button.png',
                      width: isTablet ? 22.w : 28.w,
                      height: isTablet ? 22.h : 28.h,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'Room Move',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: isTablet ? 8.sp : 15.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  SizedBox(width: 48.w),
                ],
              ),
            ),
          ),
          body: isLoading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  child: Container(
                    color: Colors.white,
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 12.h,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Image.asset(
                              'assets/images/modify_stay.png',
                              width: 34.w,
                              height: 34.h,
                            ),
                            SizedBox(width: 6.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Room Move',
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 15.sp,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black,
                                    ),
                                  ),
                                  SizedBox(height: 2.h),
                                  Text(
                                    'Moving guest from Room ${widget.roomNumber} (${widget.roomTypeName})',
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 12.sp,
                                      color: Color(0xff4B5563),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16.h),
                        SizedBox(
                          width: MediaQuery.of(context).size.width * 0.50,
                          child: buildCommonDropdown<AvailableByBranchRoomType>(
                            hint: "Room Type",
                            value: _selectedRoomType,
                            items: roomTypes,
                            isRequired: false,
                            getItemLabel: (r) => r.roomTypeName,
                            onChanged: (val) {
                              setState(() {
                                _selectedRoomType = val;
                              });
                            },
                            context: context,
                            label: null,
                          ),
                        ),
                        SizedBox(height: 16.h),
                        if (_selectedRoomType == null)
                          Center(
                            child: Padding(
                              padding: EdgeInsets.only(top: 12.h),
                              child: Text(
                                "Please select a room type to view available rooms",
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: isTablet ? 8.sp : 13.sp,
                                ),
                              ),
                            ),
                          )
                        else if (cleanRooms.isEmpty)
                          Center(
                            child: Padding(
                              padding: EdgeInsets.only(top: 12.h),
                              child: Text(
                                "No clean rooms available for this room type",
                                style: TextStyle(
                                  color: Colors.redAccent,
                                  fontSize: isTablet ? 8.sp : 13.sp,
                                ),
                              ),
                            ),
                          )
                        else
                          ...cleanRooms.map((room) {
                            return buildRoomContainer(
                              roomName: "Room ${room.roomNo}",
                              roomType: _selectedRoomType!.roomTypeName,
                              pricePerNight:
                              "₹${_selectedRoomType!.basePrice.toStringAsFixed(2)}/night",
                              statusText: "Available",
                              statusColor: const Color(0xFF34AA65),
                              imagePath: _selectedRoomType!.images.isNotEmpty
                                  ? _selectedRoomType!.images.first.imagePath
                                  : 'assets/images/rooms.png',
                              onTap: () {
                                setState(() {
                                  _selectedRoom = room;
                                });
                              },
                              isSelected: _selectedRoom?.roomNo == room.roomNo,
                            );
                          }).toList(),
                        SizedBox(height: 8.h),
                        Text(
                          'Reason for Move',
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 13.sp,
                            fontWeight: FontWeight.w500,
                            color: Color(0xff4B5563),
                          ),
                        ),
                        SizedBox(height: 4.h),
                        buildCommonDropdown<String>(
                          hint: "Select Reason",
                          value: _selectedReason,
                          items: const ['Maintenance', 'Upgrade', 'Other'],
                          isRequired: false,
                          getItemLabel: (s) => s,
                          onChanged: (val) {
                            setState(() {
                              _selectedReason = val;
                            });
                          },
                          context: context,
                        ),
                        if (_selectedReason == 'Other') ...[
                          SizedBox(height: 10.h),
                          buildLabelField(
                            hint: "e.g., Reason for move",
                            controller: _otherReasonController,
                            keyboardType: TextInputType.text,
                            isRequired: false,
                          ),
                        ],
                        SizedBox(height: 16.h),

                        SizedBox(height: 16.h),
                        Text(
                          'Billing',
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 13.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Radio<int>(
                                  value: 1,
                                  groupValue: _selectedBillingOption,
                                  onChanged: (val) {
                                    setState(() {
                                      _selectedBillingOption = val!;
                                    });
                                  },
                                  activeColor: const Color(0xFF75985E),
                                ),
                                Expanded(
                                  child: Text(
                                    'Keep current rate (₹${_effectiveCurrentNightPrice.toStringAsFixed(2)}/night)',
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 13.sp,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                Radio<int>(
                                  value: 2,
                                  groupValue: _selectedBillingOption,
                                  onChanged: (val) {
                                    setState(() {
                                      _selectedBillingOption = val!;
                                    });
                                  },
                                  activeColor: const Color(0xFF75985E),
                                ),
                                Expanded(
                                  child: Text(
                                    'Update to ${_selectedRoomType?.roomTypeName ?? "Premium Room"} standard rate'
                                    ' (₹${(_selectedRoomType?.basePrice ?? 0).toStringAsFixed(2)}/night)',
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 13.sp,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        SizedBox(height: 14.h),
                      ],
                    ),
                  ),
                ),
        );
      },
    );
  }

  Widget buildRoomContainer({
    required String roomName,
    required String roomType,
    required String pricePerNight,
    required String statusText,
    required Color statusColor,
    required String imagePath,
    bool isSelected = false,
    EdgeInsets? margin,
    VoidCallback? onTap,
  }) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: margin ?? EdgeInsets.only(bottom: 10.h),
        padding: EdgeInsets.all(8.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(
            color: isSelected ? const Color(0xFF75985E) : Colors.transparent,
            width: 1.2,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0D000000),
              offset: Offset(0, 0),
              blurRadius: 32,
              spreadRadius: 0,
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8.r),
              child: imagePath.isNotEmpty
                  ? Image.network(
                      BaseUrl.imageUrl + imagePath,
                      width: 60.w,
                      height: 60.w,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 59.45.w,
                          height: 58.w,
                          color: Colors.grey.shade300,
                          child: Icon(
                            Icons.broken_image,
                            size: 28.sp,
                            color: Colors.grey.shade600,
                          ),
                        );
                      },
                    )
                  : Container(
                      width: 60.w,
                      height: 60.w,
                      color: Colors.grey.shade300,
                      child: Icon(
                        Icons.broken_image,
                        size: 28.sp,
                        color: Colors.grey.shade700,
                      ),
                    ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        roomName,
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 14.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        pricePerNight,
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 13.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        roomType,
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 12.sp,
                          color: Color(0xffA7A7A7),
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 3.w,
                          vertical: 1.5.h,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor,
                          borderRadius: BorderRadius.circular(5.r),
                        ),
                        child: Text(
                          '● $statusText',
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 9.sp,
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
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
  }
}
