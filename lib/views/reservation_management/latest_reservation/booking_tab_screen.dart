import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/services/toaster_message/toast_service.dart';
import '../../../core/utils/helpers.dart';
import '../../../models/account/account_list_model.dart';
import '../../../models/booking/new_getall_booking_response_model.dart';
import '../../../models/record_payment/add_payment_request_model.dart';
import '../../../providers/account/account_list_provider.dart';
import '../../../providers/booking/new_getall_booking_provider.dart';
import '../../../providers/booking/special_request_provider.dart';
import '../../../providers/payment_method/payment_method_provider.dart';
import '../../../providers/record_payment/add_payment_provider.dart';
import '../../../widgets/new_label_fields.dart';
import '../../../widgets/stay_view_details/bill_payment_card.dart';
import 'booking_invoice_screen.dart';
import 'folio_tab_screen.dart';
import 'new_checkin_list_screen.dart';

class BookingTabsScreen extends StatefulWidget {
  final NewBookingRoomMapItem? booking;
  final double extraPaid;
  double extraPaidAmount;
  final double checkoutDiscount;

  BookingTabsScreen({
    super.key,
    this.booking,
    this.extraPaid = 0,
    this.extraPaidAmount = 0,
    this.checkoutDiscount = 0,
  });

  @override
  State<BookingTabsScreen> createState() => _BookingTabsScreenState();
}

class _BookingTabsScreenState extends State<BookingTabsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool isActive = false;
  bool isKeyCardAssigned = false;
  bool _showGuestRequest = false;
  bool _showRoomAllocation = false;
  final TextEditingController _guestRequestController = TextEditingController();
  final TextEditingController _allocateRoomController = TextEditingController();
  int? _selectedAccountId;
  String? _amounterror;


  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    Future.microtask(() {
      context.read<PaymentMethodProvider>().fetchPaymentMethods(
        statusType: "active",
      );
    });
  }

  bool get canEditBooking {
    return widget.booking?.bookingStatusId == 1;
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          color: Colors.white,
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: TabBar(
            controller: _tabController,
            dividerColor: Colors.transparent,
            indicator: UnderlineTabIndicator(
              borderSide: BorderSide(
                color: const Color(0xff6BA36E),
                width: 3.h,
              ),
              insets: EdgeInsets.zero,
            ),
            indicatorSize: TabBarIndicatorSize.tab,
            labelColor: const Color(0xff6BA36E),
            unselectedLabelColor: const Color(0xff1F2937),
            tabs: [
              Tab(
                child: Text(
                  "Booking Details",
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 14.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Tab(
                child: Text(
                  "Folio",
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 14.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),

        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  final isTablet = constraints.maxWidth > 600;
                  return SingleChildScrollView(
                    padding: EdgeInsets.all(16.w),
                    child: Column(
                      children: [
                        buildBookingDetailsCard(),
                        SizedBox(height: 16.h),
                        if (widget.booking?.bookingStatus != "CheckedOut")
                          _buildRoomDetailsCard(isTablet),
                        SizedBox(height: 5.h),
                      ],
                    ),
                  );
                },
              ),
              FolioTabScreen(
                booking: widget.booking,
                extraPaid: widget.extraPaid,
                checkoutDiscount: widget.checkoutDiscount,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<bool?> allocateRoomSheet() async {
    return await showModalBottomSheet<bool?>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),

      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final isTablet = ScreenUtil().screenWidth > 600;
            final specialRequestProvider = context
                .watch<SpecialRequestProvider>();

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                ),
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              "Assign Room",
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 14.sp,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xff1E2022),
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Image.asset(
                              'assets/images/close.png',
                              width: isTablet ? 10.w : 20.w,
                              height: 20.h,
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 12.h),

                      TextField(
                        controller: _allocateRoomController,
                        style: TextStyle(
                          fontSize: isTablet ? 9.sp : 12.5.sp,
                          color: Colors.black,
                        ),
                        decoration: InputDecoration(
                          hintText: "Enter Room Number",
                          hintStyle: TextStyle(
                            fontSize: isTablet ? 8.sp : 11.sp,
                            color: Colors.grey.shade400,
                          ),
                          filled: true,
                          fillColor: const Color(0xffF9FAFB),
                          contentPadding: EdgeInsets.all(10.w),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6.r),
                            borderSide: const BorderSide(
                              color: Color(0xffE5E7EB),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6.r),
                            borderSide: const BorderSide(
                              color: Color(0xffE5E7EB),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6.r),
                            borderSide: const BorderSide(
                              color: Color(0xff75985E),
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: 16.h),

                      SizedBox(
                        width: double.infinity,
                        height: isTablet ? 28.h : 36.h,
                        child: ElevatedButton(
                          onPressed: specialRequestProvider.isLoading
                              ? null
                              : () async {
                                  if (_allocateRoomController.text
                                      .trim()
                                      .isEmpty) {
                                    ToastService.showError(
                                      context,
                                      "Please enter a Room Number",
                                    );
                                    return;
                                  }

                                  if (widget.booking?.bookRoomMapId == null) {
                                    ToastService.showError(
                                      context,
                                      "Booking ID not available",
                                    );
                                    return;
                                  }

                                  final success = await specialRequestProvider
                                      .allocateRoom(
                                        bookRoomMapId:
                                            widget.booking!.bookRoomMapId!,
                                        roomNumber: _allocateRoomController.text
                                            .trim(),
                                        context: context,
                                      );

                                  if (!context.mounted) return;

                                  if (success) {
                                    ToastService.showSuccess(
                                      context,
                                      specialRequestProvider.successMessage ??
                                          "Room assigned successfully",
                                    );
                                    Navigator.of(context).pop(true);
                                  } else {
                                    ToastService.showError(
                                      context,
                                      specialRequestProvider.errorMessage ??
                                          "Failed to assign room",
                                    );
                                  }
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xff75985E),
                            disabledBackgroundColor: Colors.grey.shade400,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6.r),
                            ),
                            elevation: 0,
                          ),
                          child: specialRequestProvider.isLoading
                              ? SizedBox(
                                  width: 20.w,
                                  height: 20.h,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.meeting_room,
                                      size: isTablet ? 10.sp : 14.sp,
                                      color: Colors.white,
                                    ),
                                    SizedBox(width: 6.w),
                                    Text(
                                      "Assign Room Number",
                                      style: TextStyle(
                                        fontSize: isTablet ? 7.sp : 12.sp,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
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
  }

  Future<bool?> guestSpecialRequestSheet() async {
    return await showModalBottomSheet<bool?>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final isTablet = ScreenUtil().screenWidth > 600;
            final specialRequestProvider = context
                .watch<SpecialRequestProvider>();

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                ),
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              "Guest Special Request",
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 14.sp,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xff1E2022),
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Image.asset(
                              'assets/images/close.png',
                              width: isTablet ? 10.w : 20.w,
                              height: 20.h,
                            ),
                          ),
                        ],
                      ),

                      if (specialRequestProvider.successMessage != null &&
                          _showGuestRequest)
                        Padding(
                          padding: EdgeInsets.only(top: 8.h),
                          child: Container(
                            padding: EdgeInsets.all(8.w),
                            decoration: BoxDecoration(
                              color: Colors.green.shade50,
                              borderRadius: BorderRadius.circular(6.r),
                              border: Border.all(color: Colors.green.shade200),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.check_circle,
                                  color: Colors.green,
                                  size: 16.w,
                                ),
                                SizedBox(width: 8.w),
                                Expanded(
                                  child: Text(
                                    specialRequestProvider.successMessage!,
                                    style: TextStyle(
                                      fontSize: isTablet ? 7.sp : 11.sp,
                                      color: Colors.green.shade800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                      if (specialRequestProvider.errorMessage != null &&
                          _showGuestRequest)
                        Padding(
                          padding: EdgeInsets.only(top: 8.h),
                          child: Container(
                            padding: EdgeInsets.all(8.w),
                            decoration: BoxDecoration(
                              color: Colors.red.shade50,
                              borderRadius: BorderRadius.circular(6.r),
                              border: Border.all(color: Colors.red.shade200),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.error,
                                  color: Colors.red,
                                  size: 16.w,
                                ),
                                SizedBox(width: 8.w),
                                Expanded(
                                  child: Text(
                                    specialRequestProvider.errorMessage!,
                                    style: TextStyle(
                                      fontSize: isTablet ? 7.sp : 11.sp,
                                      color: Colors.red.shade800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      SizedBox(height: 12.h),

                      TextField(
                        controller: _guestRequestController,
                        maxLines: 3,
                        style: TextStyle(
                          fontSize: isTablet ? 9.sp : 12.5.sp,
                          color: Colors.black,
                        ),
                        decoration: InputDecoration(
                          hintText:
                              "Eg: Late check-in, extra pillows, high floor room...",
                          hintStyle: TextStyle(
                            fontSize: isTablet ? 8.sp : 11.sp,
                            color: Colors.grey.shade400,
                          ),
                          filled: true,
                          fillColor: const Color(0xffF9FAFB),
                          contentPadding: EdgeInsets.all(10.w),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6.r),
                            borderSide: const BorderSide(
                              color: Color(0xffE5E7EB),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6.r),
                            borderSide: const BorderSide(
                              color: Color(0xffE5E7EB),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6.r),
                            borderSide: const BorderSide(
                              color: Color(0xff75985E),
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: 16.h),

                      SizedBox(
                        width: double.infinity,
                        height: isTablet ? 28.h : 36.h,
                        child: ElevatedButton(
                          onPressed: specialRequestProvider.isLoading
                              ? null
                              : () async {
                                  if (_guestRequestController.text
                                      .trim()
                                      .isEmpty) {
                                    ToastService.showError(
                                      context,
                                      "Please enter a special request",
                                    );
                                    return;
                                  }

                                  if (widget.booking?.bookingId == null) {
                                    ToastService.showError(
                                      context,
                                      "Booking ID not available",
                                    );
                                    return;
                                  }
                                  setModalState(() {
                                    _showGuestRequest = true;
                                  });

                                  final success = await specialRequestProvider
                                      .addSpecialRequest(
                                        bookingId: widget.booking!.bookingId!,
                                        specialRequest: _guestRequestController
                                            .text
                                            .trim(),
                                        context: context,
                                      );

                                  if (!context.mounted) return;

                                  if (success) {
                                    ToastService.showSuccess(
                                      context,
                                      specialRequestProvider.successMessage ??
                                          "Special request added",
                                    );
                                    Navigator.of(context).pop(true);
                                  } else {
                                    ToastService.showError(
                                      context,
                                      specialRequestProvider.errorMessage ??
                                          "Failed to add special request",
                                    );
                                  }
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xff75985E),
                            disabledBackgroundColor: Colors.grey.shade400,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6.r),
                            ),
                            elevation: 0,
                          ),
                          child: specialRequestProvider.isLoading
                              ? SizedBox(
                                  width: 20.w,
                                  height: 20.h,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.send,
                                      size: isTablet ? 10.sp : 14.sp,
                                      color: Colors.white,
                                    ),
                                    SizedBox(width: 6.w),
                                    Text(
                                      "Accepted",
                                      style: TextStyle(
                                        fontSize: isTablet ? 7.sp : 12.sp,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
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
  }

  Widget buildBookingDetailsCard() {
    final b = widget.booking;

    final roomImage = (b?.roomTypeImages.isNotEmpty ?? false)
        ? b!.roomTypeImages.first.imagePath
        : null;

    final roomTitle = b?.roomTypeName ?? 'Room';
    final adults = b?.noOfAdult ?? 0;
    final children = b?.noOfChild ?? 0;
    final roomNo = b?.roomNo ?? '';
    final confirmation = b?.bookingCode ?? 'N/A';

    final noOfDays = b?.overAllBookingDetails?.noOfDays;
    final nights = noOfDays != null
        ? '$noOfDays ${noOfDays == 1 ? 'Night' : 'Nights'}'
        : '-';
    // final nights = (() {
    //   try {
    //     if (b == null) return '-';
    //     final nd = b.checkOutDate.difference(b.checkInDate).inDays;
    //     return '$nd Nights';
    //   } catch (_) {
    //     return '-';
    //   }
    // })();
    final checkIn = b?.checkInDate;
    final checkOut = b?.checkOutDate;
    final checkInStr = checkIn != null
        ? DateFormat('MMM d, yyyy (h:mm a)').format(checkIn)
        : '-';
    final checkOutStr = checkOut != null
        ? DateFormat('MMM d, yyyy (h:mm a)').format(checkOut)
        : '-';
    final bookingSource = b?.overAllBookingDetails?.source ?? 'Booking.com';
    final bookingIdText = confirmation;
    final isTablet = ScreenUtil().screenWidth > 600;
    final double advancePayment = (b?.totalPaid ?? 0) + widget.extraPaidAmount;
    final specialRequest =
        widget.booking?.overAllBookingDetails?.specialRequest;
    final allocatedRoom = widget.booking?.allocatedRoom;
    final double baseGrandTotal = b?.grandTotal ?? 0.0;
    double orderExtraTotal = 0.0;
    if (b != null && b.orderDetails.isNotEmpty) {
      debugPrint("ORDER ▶ START");

      for (final order in b!.orderDetails) {
        for (final food in order.foodDetails) {
          final double unitBase = (food.discountedPrice > 0)
              ? food.discountedPrice
              : food.price;
          final int qty = food.quantity;
          final double lineBase = unitBase * qty;

          double lineTax = 0.0;
          for (final tax in food.taxes) {
            lineTax += lineBase * (tax.taxPercentage / 100);
          }

          final double lineTotal = lineBase + lineTax;
          orderExtraTotal += lineTotal;

          debugPrint(
            "FOOD ▶ ${food.foodName} qty=$qty base=$lineBase tax=$lineTax total=$lineTotal",
          );
        }
      }

      debugPrint("ORDER ▶ orderExtraTotal=$orderExtraTotal");
    }

    final double grandTotalWithOrders = baseGrandTotal + orderExtraTotal;
    final double pendingAmount = (grandTotalWithOrders - advancePayment).clamp(
      0,
      double.infinity,
    );

    print("pendingAmount: $pendingAmount");
    return Container(
      padding: EdgeInsets.all(13.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Room Detail",
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 14.sp,
                  color: const Color(0xff4B5563),
                  fontWeight: FontWeight.w500,
                ),
              ),
              if ((widget.booking?.bookingStatus == "CheckedIn" ||
                      widget.booking?.bookingStatus == "Reserved") &&
                  pendingAmount > 0)
                InkWell(
                  onTap: () {
                    showSalesUpdateSheet(context, widget.booking);
                  },
                  child: Container(
                    height: 24.h,
                    padding: EdgeInsets.symmetric(horizontal: 8.w),
                    decoration: BoxDecoration(
                      color: const Color(0xff75985E),
                      borderRadius: BorderRadius.circular(5.r),
                    ),
                    child: Center(
                      child: Text(
                        "Add Payments",
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 7.5.sp,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 6.h),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10.r),
                child: roomImage != null && roomImage.isNotEmpty
                    ? Image.network(
                        roomImage,
                        height: isTablet ? 40.h : 50.h,
                        width: isTablet ? 50.w : 60.w,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Image.asset(
                          "assets/images/rooms.png",
                          height: isTablet ? 40.h : 50.h,
                          width: isTablet ? 50.h : 60.w,
                          fit: BoxFit.cover,
                        ),
                      )
                    : Image.asset(
                        "assets/images/rooms.png",
                        height: isTablet ? 40.h : 50.h,
                        width: isTablet ? 50.w : 60.w,
                        fit: BoxFit.cover,
                      ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Text(
                            roomTitle,
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 14.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xff1F2937),
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (widget.booking?.allocatedRoom != null &&
                            widget.booking!.allocatedRoom!.isNotEmpty &&
                            canEditBooking) ...[
                          SizedBox(width: 6.w),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8.w,
                              vertical: 3.h,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(4.r),
                            ),
                            child: Text(
                              widget.booking!.allocatedRoom!,
                              style: TextStyle(
                                fontSize: isTablet ? 7.sp : 11.sp,
                                fontWeight: FontWeight.w700,
                                color: Colors.green.shade700,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    SizedBox(height: 1.h),
                    Row(
                      children: [
                        Icon(
                          Icons.people,
                          size: isTablet ? 8.sp : 14.sp,
                          color: const Color(0xffC28C30),
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          "$adults Adults, $children Child${children == 1 ? '' : 'ren'}",
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 11.sp,
                            color: const Color(0xff6B7280),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 3.h),
                    Row(
                      children: [
                        if (roomNo.isNotEmpty)
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 7.w,
                              vertical: 2.h,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFECECEC),
                              borderRadius: BorderRadius.circular(4.r),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  roomNo,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: isTablet ? 8.sp : 12.sp,
                                  ),
                                ),

                              ],
                            ),
                          ),
                        if (b?.overAllBookingDetails?.isVipGuest ==
                            true) ...[
                          SizedBox(width: 4.w),
                          Image.asset(
                            'assets/images/vip.png',
                            width: isTablet ? 10.w : 14.w,
                            height: isTablet ? 10.h : 14.h,
                          ),
                        ],
                      ],
                    ),

                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: 8.h),
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Booking ID",
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 13.sp,
                      color: Color(0xff4B5563),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    "Confirmation #: ",
                    style: TextStyle(
                      color: Color(0xffB54D1D),
                      fontSize: isTablet ? 8.sp : 13.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    bookingIdText,
                    style: TextStyle(
                      color: Color(0xff1F2937),
                      fontSize: isTablet ? 8.sp : 11.5.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              Spacer(),
              SizedBox(
                height: isTablet ? 20.h : 25.h,
                width: isTablet ? 80.w : 110.w,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xff75985E),
                    padding: EdgeInsets.zero,
                    elevation: 0,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5.r),
                    ),
                  ),
                  onPressed: () {
                    final booking = widget.booking;
                    final bookingRoomMapId = booking?.bookRoomMapId;

                    if (bookingRoomMapId == null) {
                      ToastService.showError(
                        context,
                        "Booking RoomMap ID not available",
                      );
                      return;
                    }

                    pushFast(
                      context,
                      BookingInvoiceScreen(bookingRoomMapId: bookingRoomMapId),
                      ms: 100,
                    );
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        "assets/images/payment_termss.png",
                        height: isTablet ? 10.h : 14.h,
                        width: isTablet ? 10.w : 14.w,
                        color: Colors.white,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        "Invoice Preview",
                        style: TextStyle(
                          fontSize: isTablet ? 7.sp : 11.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 5.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Booking Source",
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 13.sp,
                      color: const Color(0xff4B5563),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 3.h),
                  Row(
                    children: [
                      Image.asset(
                        "assets/images/upload.png",
                        height: isTablet ? 10.h : 13.h,
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        bookingSource,
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 12.sp,
                          color: const Color(0xff1F2937),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "Number of Nights",
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 13.sp,
                      color: const Color(0xff4B5563),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    noOfDays != null ? nights : '-',
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 12.sp,
                      color: const Color(0xff1F2937),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),

          SizedBox(height: 8.h),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: const Color(0xffEEF3FF),
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _dateColumn("Check-in", checkInStr),
                _dateColumn("Check-out", checkOutStr),
              ],
            ),
          ),
          if (canEditBooking) ...[
            SizedBox(height: 4.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 6.h),
              child: Column(
                children: [
                  if (specialRequest != null &&
                      specialRequest.trim().isNotEmpty)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Special Request",
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 13.sp,
                                  color: const Color(0xff4B5563),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                specialRequest,
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                  color: const Color(0xff1F2937),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: () async {
                            _guestRequestController.text =
                                widget
                                    .booking
                                    ?.overAllBookingDetails
                                    ?.specialRequest ??
                                "";
                            final result = await guestSpecialRequestSheet();
                            if (result == true && mounted) {
                              final bookingProvider = context
                                  .read<RoomSeparatedBookingProvider>();
                              await bookingProvider.fetchBookings();
                              Navigator.pop(context);
                            }
                          },

                          child: Padding(
                            padding: EdgeInsets.only(top: 2.h),
                            child: Image.asset(
                              'assets/images/edit_details_page.png',
                              width: isTablet ? 9.w : 16.w,
                              height: isTablet ? 9.h : 16.h,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ],
                    )
                  else
                    _actionRow(
                      title: "Add Special Request",
                      onTap: () async {
                        _guestRequestController.text =
                            widget
                                .booking
                                ?.overAllBookingDetails
                                ?.specialRequest ??
                            "";
                        final result = await guestSpecialRequestSheet();
                        if (result == true && mounted) {
                          final bookingProvider = context
                              .read<RoomSeparatedBookingProvider>();
                          await bookingProvider.fetchBookings();
                          Navigator.pop(context);
                        }
                      },
                    ),

                  SizedBox(height: 10.h),
                  if (allocatedRoom != null && allocatedRoom.isNotEmpty)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Room Allocated",
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 13.sp,
                                  color: const Color(0xff4B5563),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              RichText(
                                text: TextSpan(
                                  text: "Room No: ",
                                  style: TextStyle(
                                    color: const Color(0xff000000),
                                    fontSize: isTablet ? 8.sp : 12.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  children: [
                                    TextSpan(
                                      text: allocatedRoom,
                                      style: TextStyle(
                                        color: const Color(0xff34AA65),
                                        fontSize: isTablet ? 8.sp : 12.sp,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: () async {
                            _allocateRoomController.text = allocatedRoom;
                            final result = await allocateRoomSheet();
                            if (result == true && mounted) {
                              final bookingProvider = context
                                  .read<RoomSeparatedBookingProvider>();
                              await bookingProvider.fetchBookings();
                              Navigator.pop(context);
                            }
                          },

                          child: Padding(
                            padding: EdgeInsets.only(top: 2.h),
                            child: Image.asset(
                              'assets/images/edit_details_page.png',
                              width: isTablet ? 9.w : 16.w,
                              height: isTablet ? 9.h : 16.h,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ],
                    )
                  else
                    _actionRow(
                      title: "Allocate Room",
                      onTap: () async {
                        _allocateRoomController.text =
                            widget.booking?.allocatedRoom ?? "";

                        final result = await allocateRoomSheet();

                        if (result == true && mounted) {
                          final bookingProvider = context
                              .read<RoomSeparatedBookingProvider>();
                          await bookingProvider.fetchBookings();
                          Navigator.pop(context);
                        }
                      },
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _actionRow({required String title, required VoidCallback onTap}) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8.r),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 4.h),
        child: Row(
          children: [
            Container(
              width: isTablet ? 12.w : 22.w,
              height: isTablet ? 12.w : 22.w,
              decoration: const BoxDecoration(
                color: Color(0xff22C55E),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.add,
                color: Colors.white,
                size: isTablet ? 9.r : 16.r,
              ),
            ),
            SizedBox(width: 12.w),
            Text(
              title,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 14.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xff1F2937),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _selectRoomCard() {
    final isTablet = ScreenUtil().screenWidth > 600;

    return Consumer<SpecialRequestProvider>(
      builder: (context, specialRequestProvider, child) {
        bool isAllocatingRoom =
            specialRequestProvider.isLoading &&
            _allocateRoomController.text.isNotEmpty;

        return Container(
          width: double.infinity,
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: () {
                  setState(() {
                    _showRoomAllocation = !_showRoomAllocation;
                  });
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Enter Room number",
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 13.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xff1F2937),
                      ),
                    ),
                    Icon(
                      _showRoomAllocation
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      color: Colors.grey.shade600,
                    ),
                  ],
                ),
              ),
              SizedBox(height: 5.h),
              dottedSeparator(),

              if (specialRequestProvider.successMessage != null &&
                  _showRoomAllocation)
                Padding(
                  padding: EdgeInsets.only(top: 8.h),
                  child: Container(
                    padding: EdgeInsets.all(8.w),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(6.r),
                      border: Border.all(color: Colors.green.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.check_circle,
                          color: Colors.green,
                          size: 16.w,
                        ),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: Text(
                            specialRequestProvider.successMessage!,
                            style: TextStyle(
                              fontSize: isTablet ? 7.sp : 11.sp,
                              color: Colors.green.shade800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              if (specialRequestProvider.errorMessage != null &&
                  _showRoomAllocation)
                Padding(
                  padding: EdgeInsets.only(top: 8.h),
                  child: Container(
                    padding: EdgeInsets.all(8.w),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(6.r),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.error, color: Colors.red, size: 16.w),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: Text(
                            specialRequestProvider.errorMessage!,
                            style: TextStyle(
                              fontSize: isTablet ? 7.sp : 11.sp,
                              color: Colors.red.shade800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              if (_showRoomAllocation) ...[
                SizedBox(height: 10.h),
                TextField(
                  controller: _allocateRoomController,
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 12.5.sp,
                    color: Colors.black,
                  ),
                  decoration: InputDecoration(
                    hintText: "Eg: G01",
                    hintStyle: TextStyle(
                      fontSize: isTablet ? 7.sp : 11.sp,
                      color: Colors.grey.shade400,
                    ),
                    filled: true,
                    fillColor: const Color(0xffF9FAFB),
                    contentPadding: EdgeInsets.all(10.w),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6.r),
                      borderSide: const BorderSide(color: Color(0xffE5E7EB)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6.r),
                      borderSide: const BorderSide(color: Color(0xffE5E7EB)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6.r),
                      borderSide: const BorderSide(color: Color(0xff75985E)),
                    ),
                  ),
                ),
                SizedBox(height: 12.h),

                // Add extra space at the bottom when keyboard is visible
                SizedBox(
                  width: double.infinity,
                  height: isTablet ? 28.h : 36.h,
                  child: ElevatedButton(
                    onPressed: specialRequestProvider.isLoading
                        ? null
                        : () async {
                            if (_allocateRoomController.text.trim().isEmpty) {
                              ToastService.showError(
                                context,
                                "Please enter a Room Number",
                              );
                              return;
                            }

                            if (widget.booking?.bookRoomMapId == null) {
                              ToastService.showError(
                                context,
                                "Booking ID not available",
                              );
                              return;
                            }

                            final success = await specialRequestProvider
                                .allocateRoom(
                                  bookRoomMapId: widget.booking!.bookRoomMapId,
                                  roomNumber: _allocateRoomController.text
                                      .trim(),
                                  context: context,
                                );

                            if (success) {
                              final parentContext = context;

                              _allocateRoomController.clear();

                              final bookingProvider =
                                  Provider.of<RoomSeparatedBookingProvider>(
                                    parentContext,
                                    listen: false,
                                  );
                              await bookingProvider.fetchBookings();

                              if (mounted) {
                                Navigator.pop(parentContext);
                                ToastService.showSuccess(
                                  parentContext,
                                  "Room Number Saved Successfully",
                                );
                              }
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xff75985E),
                      disabledBackgroundColor: Colors.grey.shade400,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                      elevation: 0,
                    ),
                    child: isAllocatingRoom
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 18.w,
                                height: 18.h,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              ),
                              SizedBox(width: 8.w),
                              Text(
                                "Assigning...",
                                style: TextStyle(
                                  fontSize: isTablet ? 7.sp : 12.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          )
                        : specialRequestProvider.isLoading
                        ? SizedBox(
                            width: 20.w,
                            height: 20.h,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.meeting_room,
                                size: isTablet ? 10.sp : 14.sp,
                                color: Colors.white,
                              ),
                              SizedBox(width: 6.w),
                              Text(
                                "Assign Room Number",
                                style: TextStyle(
                                  fontSize: isTablet ? 7.sp : 12.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),

                SizedBox(
                  height: MediaQuery.of(context).viewInsets.bottom > 0
                      ? MediaQuery.of(context).viewInsets.bottom + 10.h
                      : 0,
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _dateColumn(String label, String date) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: const Color(0xff475CB2),
            fontWeight: FontWeight.w700,
            fontSize: isTablet ? 8.sp : 12.sp,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          date,
          style: TextStyle(
            color: const Color(0xff000000),
            fontWeight: FontWeight.w500,
            fontSize: isTablet ? 8.sp : 11.sp,
          ),
        ),
      ],
    );
  }

  Widget _buildRoomDetailsCard(bool isTablet) {
    return _cardContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Room Key Details'),
          SizedBox(height: 5.h),
          dottedSeparator(),
          SizedBox(height: 8.h),

          if (widget.booking != null)
            _roomDetailItem(widget.booking!, isTablet)
          else
            Text(
              'No room details available',
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 11.sp,
                color: Colors.grey,
              ),
            ),
        ],
      ),
    );
  }

  Widget _cardContainer({required Widget child}) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _roomDetailItem(NewBookingRoomMapItem room, bool isTablet) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8.r),
            child:
                (room.roomTypeImages.isNotEmpty &&
                    room.roomTypeImages.first.imagePath.isNotEmpty)
                ? Image.network(
                    room.roomTypeImages.first.imagePath,
                    width: 55.w,
                    height: 55.w,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        _buildDefaultRoomImage(isTablet),
                  )
                : _buildDefaultRoomImage(isTablet),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              room.roomTypeName,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 2,
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 13.sp,
                                fontWeight: FontWeight.w700,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                          if (room.roomNo != null &&
                              room.roomNo!.isNotEmpty) ...[
                            SizedBox(width: 8.w),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 7.w,
                                vertical: 3.h,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(4.r),
                              ),
                              child: Text(
                                room.roomNo!,
                                style: TextStyle(
                                  fontSize: isTablet ? 6.sp : 12.sp,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    SizedBox(width: 8.w),
                  ],
                ),
                SizedBox(height: 2.h),
                Row(
                  children: [
                    Icon(
                      Icons.people_alt_outlined,
                      size: isTablet ? 8.sp : 15.sp,
                      color: Colors.orange.shade700,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      '${room.noOfAdult} Adults, ${room.noOfChild} Children',
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 10.sp,
                        color: Color(0xff6B7280),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4.h),
                Row(
                  children: [
                    isKeyCardAssigned
                        ? Row(
                            children: [
                              Image.asset(
                                'assets/images/key.png',
                                width: isTablet ? 9.w : 14.w,
                                height: isTablet ? 9.h : 14.h,
                                fit: BoxFit.contain,
                                color: Color(0xff1FA155),
                              ),
                              SizedBox(width: 4.w),
                              Text(
                                "Key Card Assigned",
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 11.sp,
                                  color: Color(0xff1FA155),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          )
                        : SizedBox(
                            width: isTablet ? 90.w : 120.w,
                            height: isTablet ? 24.h : 29.h,
                            child: Container(
                              margin: EdgeInsets.all(1.w),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFF7D6E),
                                borderRadius: BorderRadius.circular(
                                  isTablet ? 4.r : 6.r,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFFA7663),
                                    blurRadius: 0,
                                    spreadRadius: 0,
                                    offset: const Offset(0, 0),
                                  ),
                                ],
                              ),
                              child: InkWell(
                                onTap: () {
                                  setState(() {
                                    isKeyCardAssigned = true;
                                  });
                                },
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Image.asset(
                                      'assets/images/key.png',
                                      width: isTablet ? 9.w : 14.w,
                                      height: isTablet ? 9.h : 14.h,
                                      fit: BoxFit.contain,
                                    ),
                                    SizedBox(width: 3.w),
                                    Text(
                                      "Assign Key Card",
                                      style: TextStyle(
                                        fontSize: isTablet ? 7.sp : 11.sp,
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                    SizedBox(width: 5.w),
                    SizedBox(
                      width: isTablet ? 30.w : 38.w,
                      height: isTablet ? 20.h : 27.h,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Color(0xFF4C47B2),
                          borderRadius: BorderRadius.circular(
                            isTablet ? 4.r : 6.r,
                          ),
                        ),
                        child: Center(
                          child: InkWell(
                            onTap: () {
                              showAutomationStatusDialog(context);
                            },
                            child: Image.asset(
                              'assets/images/connect.png',
                              width: isTablet ? 9.w : 18.w,
                              height: isTablet ? 9.h : 18.h,
                              fit: BoxFit.contain,
                            ),
                          ),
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
    );
  }

  Widget _buildDefaultRoomImage(bool isTablet) {
    return Image.asset(
      'assets/images/rooms.png',
      width: 55.w,
      height: 55.w,
      fit: BoxFit.cover,
    );
  }

  void showAutomationStatusDialog(BuildContext context) {
    bool guestKeycardActive = true;
    bool powerOn = true;
    final isTablet = ScreenUtil().screenWidth > 600;
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, dialogSetState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.r),
              ),
              backgroundColor: Colors.white,
              insetPadding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Container(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Automation Status",
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 16.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.of(context).pop(),
                          child: Image.asset(
                            'assets/images/oneclose.png',
                            width: isTablet ? 20.w : 22.w,
                            height: isTablet ? 20.h : 22.h,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 16.h),
                    Row(
                      children: [
                        Image.asset(
                          'assets/images/settings.png',
                          width: isTablet ? 30.w : 40.w,
                          height: isTablet ? 30.h : 40.h,
                          fit: BoxFit.contain,
                        ),
                        SizedBox(width: 4.w),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Power ON",
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 13.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                "Guest Keycard detected in power slot.",
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 10.sp,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Transform.scale(
                          scale: 0.7,
                          child: Material(
                            type: MaterialType.transparency,
                            child: SwitchTheme(
                              data: SwitchThemeData(
                                thumbColor: MaterialStateProperty.all(
                                  Colors.white,
                                ),
                                trackColor:
                                    MaterialStateProperty.resolveWith<Color>((
                                      states,
                                    ) {
                                      return states.contains(
                                            MaterialState.selected,
                                          )
                                          ? const Color(0xFF2563EB)
                                          : const Color(0xFFE0E0E0);
                                    }),
                                trackOutlineColor: MaterialStateProperty.all(
                                  Colors.transparent,
                                ),
                                trackOutlineWidth: MaterialStateProperty.all(
                                  0.0,
                                ),
                              ),
                              child: Switch(
                                value: isActive,
                                onChanged: (value) {
                                  dialogSetState(() {
                                    isActive = value;
                                  });
                                  this.setState(() {});
                                },
                                materialTapTargetSize:
                                    MaterialTapTargetSize.padded,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 10.h),
                    Row(
                      children: [
                        Image.asset(
                          'assets/images/keycard.png',
                          width: isTablet ? 30.w : 40.w,
                          height: isTablet ? 30.h : 40.h,
                          fit: BoxFit.contain,
                        ),
                        SizedBox(width: 4.w),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Guest Keycard Active",
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 13.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                "Last Scanned : 10:12 AM",
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 10.sp,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),

                        Transform.scale(
                          scale: 0.7,
                          child: Material(
                            type: MaterialType.transparency,
                            child: SwitchTheme(
                              data: SwitchThemeData(
                                thumbColor: MaterialStateProperty.all(
                                  Colors.white,
                                ),
                                trackColor:
                                    MaterialStateProperty.resolveWith<Color>((
                                      states,
                                    ) {
                                      return states.contains(
                                            MaterialState.selected,
                                          )
                                          ? const Color(0xFF2563EB)
                                          : const Color(0xFFE0E0E0);
                                    }),
                                trackOutlineColor: MaterialStateProperty.all(
                                  Colors.transparent,
                                ),
                                trackOutlineWidth: MaterialStateProperty.all(
                                  0.0,
                                ),
                              ),
                              child: Switch(
                                value: isActive,
                                onChanged: (value) {
                                  dialogSetState(() {
                                    isActive = value;
                                  });
                                  this.setState(() {});
                                },
                                materialTapTargetSize:
                                    MaterialTapTargetSize.padded,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 10.h),
                    Row(
                      children: [
                        Image.asset(
                          'assets/images/tv.png',
                          width: 40.w,
                          height: 40.h,
                          fit: BoxFit.contain,
                        ),
                        SizedBox(width: 4.w),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "TV ON",
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 13.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                "TV is powered on through guest keycard.",
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 10.sp,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),

                        Transform.scale(
                          scale: 0.7,
                          child: Material(
                            type: MaterialType.transparency,
                            child: SwitchTheme(
                              data: SwitchThemeData(
                                thumbColor: MaterialStateProperty.all(
                                  Colors.white,
                                ),
                                trackColor:
                                    MaterialStateProperty.resolveWith<Color>((
                                      states,
                                    ) {
                                      return states.contains(
                                            MaterialState.selected,
                                          )
                                          ? const Color(0xFF2563EB)
                                          : const Color(0xFFE0E0E0);
                                    }),
                                trackOutlineColor: MaterialStateProperty.all(
                                  Colors.transparent,
                                ),
                                trackOutlineWidth: MaterialStateProperty.all(
                                  0.0,
                                ),
                              ),
                              child: Switch(
                                value: isActive,
                                onChanged: (value) {
                                  dialogSetState(() {
                                    isActive = value;
                                  });
                                  this.setState(() {});
                                },
                                materialTapTargetSize:
                                    MaterialTapTargetSize.padded,
                              ),
                            ),
                          ),
                        ),
                      ],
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

  Widget _sectionTitle(String text, [TextStyle? style]) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Text(
      text,
      style:
          style ??
          TextStyle(
            fontSize: isTablet ? 8.sp : 13.sp,
            color: Colors.green.shade700,
            fontWeight: FontWeight.w800,
          ),
    );
  }
}

Future<void> showSalesUpdateSheet(
  BuildContext context,
  NewBookingRoomMapItem? booking,
) async {
  AccountModel? selectedAccount;

  final isTablet = ScreenUtil().screenWidth > 600;
  final TextEditingController amountController = TextEditingController();
  final TextEditingController referenceController = TextEditingController();

  // --- START PENDING AMOUNT CALCULATION ---
  final double baseGrandTotal = booking?.grandTotal ?? 0.0;
  final double totalPaid = booking?.totalPaid ?? 0.0;
  double orderExtraTotal = 0.0;

  if (booking != null && booking.orderDetails.isNotEmpty) {
    for (final order in booking.orderDetails) {
      for (final food in order.foodDetails) {
        final double unitBase = (food.discountedPrice > 0)
            ? food.discountedPrice
            : food.price;
        final double lineBase = unitBase * food.quantity;
        double lineTax = 0.0;
        for (final tax in food.taxes) {
          lineTax += lineBase * (tax.taxPercentage / 100);
        }
        orderExtraTotal += (lineBase + lineTax);
      }
    }
  }

  final double pendingAmount = (baseGrandTotal + orderExtraTotal - totalPaid)
      .clamp(0, double.infinity);
  String? selectedPaymentMethod;
  String? selectedOtaStatus;
  int? selectedAccountId;
  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
    builder: (context) {
      String? _amountErrorText;

      return StatefulBuilder(
        builder: (context, setState) {
          // bool shouldShowAccountDropdown =
          //     selectedPaymentMethod == "Card" ||
          //     selectedPaymentMethod == "UPI" ||
          //     selectedPaymentMethod == "POS" ||
          //     (selectedPaymentMethod == "OTA" &&
          //         selectedOtaStatus == "Paid at Hotel");
          bool _requiresBankAccount(String? method) {
            final m = method?.replaceAll(" ", "").toLowerCase();
            return m == "card" ||
                m == "paytm" ||
                m == "upi" ||
                m == "pos" ||
                m == "pos-indianbank";
          }
          bool shouldShowAccountDropdown =
          _requiresBankAccount(selectedPaymentMethod);

          return Consumer<AddPaymentProvider>(
            builder: (context, paymentProvider, child) {
              return Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                ),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(10.r),
                    ),
                  ),
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 20.w,
                        vertical: 10.h,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          /// Header
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Record Payment",
                                style: AppTextStyles.baseTextStyle().copyWith(
                                  fontSize: isTablet ? 8.sp : 13.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (paymentProvider.isLoading)
                                SizedBox(
                                  width: 20.w,
                                  height: 20.h,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      const Color(0xff75985E),
                                    ),
                                  ),
                                )
                              else
                                GestureDetector(
                                  onTap: () => Navigator.pop(context),
                                  child: Image.asset(
                                    'assets/images/close.png',
                                    width: isTablet ? 15.w : 21.w,
                                    height: isTablet ? 15.h : 21.h,
                                  ),
                                ),
                            ],
                          ),
                          SizedBox(height: 10.h),

                          buildLabelField(
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'[0-9.]'),
                              ),
                            ],
                            label:
                                "Payment Amount (Max: ₹${pendingAmount.toStringAsFixed(2)})",
                            hint: "Enter amount",
                            controller: amountController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            prefixIcon: const Icon(
                              Icons.currency_rupee,
                              size: 20,
                            ),
                            errorText: _amountErrorText,
                            onChanged: (value) {
                              if (value.isEmpty) return;

                              final double? enteredAmount = double.tryParse(
                                value,
                              );
                              if (enteredAmount != null &&
                                  enteredAmount > pendingAmount) {
                                amountController.text = pendingAmount
                                    .toStringAsFixed(2);

                                amountController.selection =
                                    TextSelection.fromPosition(
                                      TextPosition(
                                        offset: amountController.text.length,
                                      ),
                                    );
                                setState(() {
                                  _amountErrorText =
                                      "Amount cannot exceed pending balance";
                                });
                                // ToastService.showError(
                                //   context,
                                //   "Amount cannot exceed pending balance",
                                // );
                              }
                            },
                          ),
                          SizedBox(height: 10.h),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Consumer<PaymentMethodProvider>(
                                builder: (context, value, child) {
                                  return Expanded(
                                    child: buildNewDropdown<String>(
                                      label: 'Payment Method',
                                      hint: 'Select Method',
                                      value: selectedPaymentMethod,
                                      items:
                                          value.activePaymentMethods
                                              .map(
                                                (e) => e.name,
                                              ) // 👈 change to your string field
                                              .toList() ??
                                          [],

                                      // items: const [
                                      //   'Cash',
                                      //   'POS - Indian Bank',
                                      //   'Paytm',
                                      //   'PrepaidWithOTA',
                                      // ],
                                      onChanged: (val) {
                                        setState(() {
                                          selectedPaymentMethod = val;

                                          if (!_requiresBankAccount(val)) {
                                            selectedAccountId = null;
                                          }
                                        });
                                      },
                                      getItemLabel: (m) => m,
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Please select payment method';
                                        }
                                        return null;
                                      },
                                    ),
                                  );
                                },
                              ),

                              if (selectedPaymentMethod != null)
                                Padding(
                                  padding: EdgeInsets.only(
                                    left: 8.w,
                                    top: 22.h,
                                  ),
                                  child: GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        selectedPaymentMethod = null;
                                        selectedOtaStatus = null;
                                        selectedAccountId = null;
                                        referenceController.clear();
                                      });
                                    },
                                    child: Icon(
                                      Icons.clear,
                                      size: isTablet ? 10.sp : 18.sp,
                                      color: Colors.redAccent,
                                    ),
                                  ),
                                ),
                            ],
                          ),

                          // if (selectedPaymentMethod == 'OTA')
                          //   buildNewDropdown<String>(
                          //     label: 'OTA Payment Status',
                          //     hint: 'Select Status',
                          //     value: selectedOtaStatus,
                          //     items: const [
                          //       'Prepaid with OTA',
                          //       'Paid at Hotel',
                          //     ],
                          //     onChanged: (val) {
                          //       setState(() => selectedOtaStatus = val);
                          //     },
                          //     getItemLabel: (m) => m,
                          //   ),
                          if (shouldShowAccountDropdown) ...[
                            SizedBox(height: 10.h),
                            Consumer<AccountsListProvider>(
                              builder: (context, accountProvider, child) {
                                final activeAccounts = accountProvider.accounts
                                    .where((a) => a.status == true)
                                    .toList();

                                return buildNewDropdown<AccountModel>(
                                  label: 'By Account',
                                  hint: 'Select Account',
                                  // value: selectedAccountId,
                                  value: selectedAccount,
                                  isRequired: false,
                                  items: activeAccounts,
                                  onChanged: (acc) {
                                    setState(() {
                                      selectedAccount = acc;
                                      selectedAccountId = acc?.accountId;
                                    });
                                  },
                                  getItemLabel: (acc) {
                                    final nick = acc.bankNickName?.trim();
                                    return nick == null || nick.isEmpty
                                        ? acc.bankAccountNo
                                        : "${acc.bankAccountNo} ($nick)";
                                  },
                                  // items: activeAccounts
                                  //     .map((a) => a.accountId)
                                  //     .toList(),
                                  // onChanged: (val) {
                                  //   setState(() => selectedAccountId = val);
                                  // },
                                  // getItemLabel: (id) => activeAccounts
                                  //     .firstWhere((a) => a.accountId == id)
                                  //     .bankName,
                                );
                              },
                            ),
                          ],

                          SizedBox(height: 10.h),

                          buildLabelField(
                            label: "Payment Reference",
                            hint: "Enter reference/transaction IDs",
                            controller: referenceController,
                            keyboardType: TextInputType.text,
                            isRequired: false,
                          ),

                          SizedBox(height: 16.h),

                          ElevatedButton(
                            onPressed: paymentProvider.isLoading
                                ? null
                                : () async {
                                    if (amountController.text.isEmpty) {
                                      ToastService.showError(
                                        context,
                                        "Please enter amount",
                                      );
                                      return;
                                    }

                                    if (selectedPaymentMethod == null) {
                                      ToastService.showError(
                                        context,
                                        "Please select payment method",
                                      );
                                      return;
                                    }
                                    if (_requiresBankAccount(selectedPaymentMethod) &&
                                        selectedAccountId == null) {
                                      ToastService.showError(
                                        context,
                                        "Please select bank account for ${selectedPaymentMethod}",
                                      );
                                      return;
                                    }

                                    final amount = double.tryParse(
                                      amountController.text,
                                    );
                                    if (amount == null || amount <= 0) {
                                      ToastService.showError(
                                        context,
                                        "Please enter valid amount",
                                      );
                                      return;
                                    }

                                    if (booking?.bookRoomMapId == null) {
                                      ToastService.showError(
                                        context,
                                        "Booking ID not available",
                                      );
                                      return;
                                    }

                                    final paymentRequest =
                                        AddPaymentRequestModel(
                                          bookingRoomMapId:
                                              booking!.bookRoomMapId!,
                                          paymentDetails: [
                                            PaymentDetailModel(
                                              amount: amount,
                                              paymentType:
                                                  selectedPaymentMethod!,
                                              otaPaymentStatus:
                                                  selectedPaymentMethod ==
                                                      'PrepaidWithOTA'
                                                  ? 'Prepaid with OTA'
                                                  : null,

                                              paymentReference:
                                                  referenceController
                                                      .text
                                                      .isNotEmpty
                                                  ? referenceController.text
                                                  : null,
                                              accountId: selectedAccountId,
                                            ),
                                          ],
                                        );

                                    final success = await paymentProvider
                                        .addPayment(paymentRequest);

                                    if (success && context.mounted) {
                                      final provider =
                                          Provider.of<
                                            RoomSeparatedBookingProvider
                                          >(context, listen: false);

                                      final List<int> checkedInStatusIds = [
                                        1,
                                        2,
                                      ];

                                      provider.setFilters(
                                        bookingStatusId: checkedInStatusIds,
                                        arrivalDate: DateFormat(
                                          'yyyy-MM-dd',
                                        ).format(DateTime.now()),
                                      );

                                      await provider.fetchBookings();

                                      if (!context.mounted) return;
                                      Navigator.pushAndRemoveUntil(context,
                                        MaterialPageRoute(builder: (_) => CheckedInReservationListScreen(initialDate: DateTime.now(),),
                                        ),
                                        (route) => false,
                                      );

                                      ToastService.showSuccess(
                                        context,
                                        "Payment recorded successfully!",
                                      );
                                    }
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xff75985E),
                              disabledBackgroundColor: Colors.grey.shade300,
                              minimumSize: Size(
                                double.infinity,
                                isTablet ? 28.h : 37.h,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                            ),
                            child: paymentProvider.isLoading
                                ? SizedBox(
                                    width: 20.w,
                                    height: 20.h,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white,
                                      ),
                                    ),
                                  )
                                : Text(
                                    'Record Payment',
                                    style: AppTextStyles.baseTextStyle()
                                        .copyWith(
                                          color: Colors.white,
                                          fontSize: isTablet ? 8.sp : 13.sp,
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                          ),
                          SizedBox(height: 10.h),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      );
    },
  );
}
