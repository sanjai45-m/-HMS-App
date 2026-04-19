import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/stay_view/stay_view_details/recent_activity_list.dart';
import 'package:hms_backoffice/views/stay_view/stay_view_details/stay_view_room_transfer.dart';

import '../../../core/utils/helpers.dart';
import '../../../models/stay_view/stay_view_model.dart';
import '../../../widgets/stay_view_details/bill_payment_card.dart';
import '../../../widgets/stay_view_details/guest_information_card.dart';
import '../../../widgets/stay_view_details/housekeeping_card.dart';
import '../../../widgets/stay_view_details/modify_stay.dart';
import '../../../widgets/stay_view_details/room_details_card.dart';
import '../stay_view_checkout_page.dart';
import 'booking_history.dart';

class StayViewDetailsScreen extends StatelessWidget {
  final RoomDetail room;
  final RoomType roomType;
  final DateTime selectedDate;

  const StayViewDetailsScreen({
    super.key,
    required this.room,
    required this.roomType,
    required this.selectedDate,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isTablet = screenWidth > 600;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          elevation: 0,
          toolbarHeight: 40.h,
          backgroundColor: const Color(0xFF567A3F),
          title: Row(
            children: [
              GestureDetector(
                onTap: () => handleBackAction(context, BackAction.pop),
                child: Image.asset(
                  'assets/images/white_back_button.png',
                  width: isTablet ? 20.w : 28.w,
                  height: isTablet ? 20.h : 28.h,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      'Room ${room.roomNumber} — ${roomType.roomTypeName}',
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 14.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        backgroundColor: const Color(0xFFF9F9F9),
        body: SafeArea(
          child: Column(
            children: [
              Container(
                color: const Color(0xFF567A3F),
                child: TabBar(
                  indicatorColor: const Color(0xFF2FB66A),
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.white,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: isTablet ? 8.sp : 12.sp,
                  ),
                  unselectedLabelStyle: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: isTablet ? 8.sp : 12.sp,
                  ),
                  tabs: const [
                    Tab(text: 'Stay Details'),
                    Tab(text: 'Booking History'),
                    Tab(text: 'Recent Activity'),
                  ],
                ),
              ),

              Expanded(
                child: TabBarView(
                  children: [
                    SingleChildScrollView(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 12.h,
                      ),
                      child: Column(
                        children: [
                          GuestInformationCard(room: room),
                          SizedBox(height: 4.h),
                          RoomDetailsCard(room: room, roomType: roomType),
                          SizedBox(height: 4.h),
                          if (room.roomStatus.toLowerCase() != 'clean ' &&
                              !room.roomStatus.toLowerCase().contains(
                                'dirty',
                              )) ...[
                            // if (!room.roomStatus.toLowerCase().contains(
                            //   'dirty',
                            // )) ...[
                          ],
                          SizedBox(height: 4.h),
                          HousekeepingCard(room: room, roomType: roomType),
                          if (room.roomStatus.toLowerCase() != 'clean ' &&
                              !room.roomStatus.toLowerCase().contains(
                                'dirty',
                              )) ...[
                            SizedBox(height: 4.h),
                            AutomationStatusCardInline(room: room),
                            SizedBox(height: 4.h),
                            BillPaymentCard(room: room),
                            SizedBox(height: 4.h),
                          ],
                        ],
                      ),
                    ),
                    BookingHistoryList(room: room, roomType: roomType,  selectedDate: selectedDate,),
                    RecentActivityList(room: room),
                  ],
                ),
              ),
            ],
          ),
        ),

        bottomNavigationBar: room.roomStatus.toLowerCase() == "occupied"
            ? Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, -5),
                    ),
                  ],
                ),
                padding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                  vertical: isTablet ? 8.h : 10.h,
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF98895E),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    isTablet ? 4.r : 5.r,
                                  ),
                                ),
                                padding: EdgeInsets.symmetric(
                                  vertical: isTablet ? 6.h : 11.h,
                                ),
                              ),
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (context) {
                                    final roomDetail =
                                        room.reservation?.roomDetail;

                                    if (roomDetail == null) {
                                      return const SizedBox.shrink();
                                    }

                                    return ModifyStay(
                                      roomNumber: room.roomNumber,
                                      roomId: room.roomId,
                                      checkoutDate: roomDetail?.checkOutDate
                                          .toString(),
                                      adultCount:
                                          room
                                              .reservation
                                              ?.roomDetail
                                              .noOfAdult ??
                                          0,
                                      childCount:
                                          room
                                              .reservation
                                              ?.roomDetail
                                              .noOfChild ??
                                          0,
                                      roomRate: roomDetail?.basePrice,

                                      bookRoomMapId: roomDetail?.bookRoomMapId,
                                      roomTypeId: roomDetail?.roomTypeId,
                                      roomNo: roomDetail?.roomNo,
                                      description: roomDetail?.roomTypeName,
                                      roomTaxDetails: roomDetail?.taxes,

                                      onCancel: () => Navigator.pop(context),
                                      onSubmit: () => Navigator.pop(context),
                                    );
                                  },
                                );
                              },

                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Image.asset(
                                    "assets/images/modified_stay.png",
                                    height: isTablet ? 10.h : 15.h,
                                    width: isTablet ? 10.w : 15.w,
                                    color: Colors.white,
                                  ),
                                  SizedBox(width: 5.w),
                                  Flexible(
                                    child: Text(
                                      "Modify Stay",
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 12.sp,
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(width: 5.w),
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF829196),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    isTablet ? 4.r : 5.r,
                                  ),
                                ),
                                padding: EdgeInsets.symmetric(
                                  vertical: isTablet ? 5.h : 11.h,
                                ),
                              ),
                              onPressed: () {

                                final roomDetail = room.reservation?.roomDetail;

                                if (roomDetail == null ||
                                    room.reservation == null) {
                                  return;
                                }
                                final basePrice = roomDetail.basePrice;
                                final int bookRoomMapId = roomDetail.bookRoomMapId;
                                pushFast(
                                  context,
                                  StayViewRoomTransferPage(
                                    branchId: room.reservation!.overAllBookingDetails.branchId,
                                    checkInDate: room.reservation!.roomDetail.checkInDate,
                                    checkOutDate: room.reservation!.roomDetail.checkOutDate,
                                    roomNumber: room.roomNumber,
                                    roomTypeName: roomType.roomTypeName,
                                    roomPrice: basePrice,
                                    bookRoomMapId: bookRoomMapId,
                                    noOfDays: room.reservation!.overAllBookingDetails.noOfDays,
                                    isOtaBooking: room.reservation!.overAllBookingDetails.isOtaBooking!,
                                  ),
                                  ms: 100,
                                );
                              },

                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Image.asset(
                                    "assets/images/room.png",
                                    height: 15.h,
                                    width: 15.w,
                                    color: Colors.white,
                                  ),
                                  SizedBox(width: 5.w),
                                  Flexible(
                                    child: Text(
                                      "Room Transfer",
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 12.sp,
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 6.h),
                      if (room.reservation != null &&
                          room.reservation!.roomDetail.bookingStatus !=
                              "CheckedOut")
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              pushFast(
                                context,
                                StayViewCheckoutPage(
                                  roomType: roomType,
                                  room: room,
                                ),
                                ms: 100,
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xff75985E),
                              padding: EdgeInsets.symmetric(
                                vertical: isTablet ? 8.h : 11.h,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  isTablet ? 4.r : 8.r,
                                ),
                              ),
                            ),
                            child: Text(
                              "Check Out",
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 12.sp,
                                fontWeight: FontWeight.w500,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              )
            : null,
      ),
    );
  }

  String _getRoomTypeName(RoomDetail room) {
    if (room.roomNumber.toLowerCase().contains('sr')) return 'Standard Room';
    if (room.roomNumber.toLowerCase().contains('s')) return 'Superior Room';
    if (room.roomNumber.toLowerCase().contains('ac')) return 'AC Room';
    return 'Room';
  }

  String _getRoomStatusText(RoomDetail room) {
    if (room.isCheckedIn) return 'Currently Occupied';
    if (room.roomStatus.toLowerCase().contains('dirty'))
      return 'Needs Cleaning';
    if (room.roomStatus.toLowerCase().contains('clean')) {
      return room.reservation != null ? 'Reserved' : 'Available';
    }
    return room.roomStatus;
  }
}

class AutomationStatusCardInline extends StatefulWidget {
  final RoomDetail room;
  final bool? hasDeviceData;
  const AutomationStatusCardInline({
    super.key,
    this.hasDeviceData,
    required this.room,
  });

  @override
  State<AutomationStatusCardInline> createState() =>
      _AutomationStatusCardInlineState();
}

class _AutomationStatusCardInlineState
    extends State<AutomationStatusCardInline> {
  RoomBookingDetail? reservation;
  bool guestKeycardActive = true;
  bool powerOn = true;
  bool tvOn = true;

  @override
  void initState() {
    super.initState();
    reservation = widget.room.reservation?.roomDetail;
  }

  @override
  Widget build(BuildContext context) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    if (reservation == null) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 12.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Image.asset('assets/images/settings.png', height: 20.h),
                SizedBox(width: 8.w),
                Text(
                  'Device Status',
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 14.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Center(
              child: Image.asset('assets/images/no_device.png', height: 100.h),
            ),
            SizedBox(height: 12.h),
            Center(
              child: Text(
                'Devices inactive until guest checks-in',
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 12.sp,
                  color: Colors.grey[600],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 12.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 0.w, vertical: 8.h),
                child: Text(
                  'Device Status',
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 14.sp,
                    fontWeight: FontWeight.w800,
                    color: Colors.black,
                  ),
                ),
              ),
              SizedBox(height: 4.h),

              _buildRowItem(
                iconPath: 'assets/images/settings.png',
                title: 'Power ON',
                subtitle: 'Guest Keycard detected in power slot.',
                value: powerOn,
                onChanged: (v) => setState(() => powerOn = v),
              ),
              SizedBox(height: 12.h),
              _buildRowItem(
                iconPath: 'assets/images/keycard.png',
                title: 'Guest Keycard Active',
                subtitle: 'Last Scanned : 10:12 AM',
                value: guestKeycardActive,
                onChanged: (v) => setState(() => guestKeycardActive = v),
              ),
              SizedBox(height: 12.h),
              _buildRowItem(
                iconPath: 'assets/images/tv.png',
                title: 'TV Power',
                subtitle: 'Television power status',
                value: tvOn,
                onChanged: (v) => setState(() => tvOn = v),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRowItem({
    required String iconPath,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // square rounded icon container (light grey)
        Container(
          width: isTablet ? 30.w : 40.w,
          height: isTablet ? 40.h : 40.w,
          decoration: BoxDecoration(
            color: const Color(0xFFF4F4F6),
            borderRadius: BorderRadius.circular(4.r),
          ),
          padding: EdgeInsets.all(8.w),
          child: Image.asset(
            iconPath,
            height: isTablet ? 60.h : 40.h,
            width: isTablet ? 60.w : 40.w,
            fit: BoxFit.contain,
          ),
        ),

        SizedBox(width: 12.w),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 13.sp,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 10.sp,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          width: 42.w,
          child: Transform.scale(
            scale: 0.8,
            child: Switch(
              value: value,
              onChanged: onChanged,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              activeTrackColor: const Color(0xFF2563EB),
              activeColor: Colors.white,
              inactiveTrackColor: const Color(0xFFE6E6E6),
            ),
          ),
        ),
      ],
    );
  }
}
