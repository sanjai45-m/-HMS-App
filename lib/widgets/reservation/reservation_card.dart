import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/utils/helpers.dart';
import '../../models/booking/get_all_booking_model.dart';
import '../../models/booking/new_getall_booking_response_model.dart';
import '../../views/reservation_management/latest_reservation/new_reservation_details_screen.dart';
import '../../views/reservation_management/reservation_details_screen.dart';

class ReservationCard extends StatelessWidget {
  final bool isTablet;
  final NewBookingRoomMapItem booking;
  final VoidCallback onMore;
  final bool canEditAndDelete;

  const ReservationCard({
    super.key,
    required this.isTablet,
    required this.booking,
    required this.onMore,
    required this.canEditAndDelete,
  });

  String _formatDate(DateTime dt) {
    final monthNames = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final d = dt.day.toString().padLeft(2, '0');
    final m = monthNames[dt.month - 1];
    final y = dt.year;
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final min = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    return '$d $m $y, $hour:$min $ampm';
  }

  String _formatTime(DateTime dt) {
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final min = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$min $ampm';
  }

  String _formatCheckInDate(DateTime dt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final checkInDay = DateTime(dt.year, dt.month, dt.day);

    if (checkInDay == today) {
      return _formatTime(dt);
    } else {
      return _formatDateShort(dt);
    }
  }

  String _formatDateShort(DateTime dt) {
    final monthNames = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final d = dt.day.toString().padLeft(2, '0');
    final m = monthNames[dt.month - 1];
    final y = dt.year;
    return '$d $m $y';
  }

  int get _calculatedNights {
    return booking.checkOutDate.difference(booking.checkInDate).inDays;
  }

  String get _primaryGuestName {
    final name =
        booking.customerDetailDto.name ??
        booking.customerDetailDto.customerName;
    if (name == null || name.trim().isEmpty) return 'N/A';
    return name;
  }

  String get _paymentStatusText {
    return booking.totalPaid > 0 ? 'Paid' : 'Pay at Hotel';
  }
  bool get canEditBooking {
    return booking?.bookingStatusId == 1;
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'checkedin':
        return const Color(0xFFC0F5E6);
      case 'checkedout':
        return const Color(0xFFE1EBFF);
      case 'reserved':
        return const Color(0xFF97E7FF);
      case 'cancelled':
        return const Color(0xFFFFF4F4);
      case 'noshow':
        return const Color(0xFF737373);
      default:
        return const Color(0xFF737373);
    }
  }

  Color _getStatusTextColor(String status) {
    switch (status.toLowerCase()) {
      case 'checkedin':
        return const Color(0xFF222222);
      case 'checkedout':
        return const Color(0xFF1D68FF);
      case 'reserved':
        return Color(0xFF222222);
      case 'cancelled':
        return const Color(0xFFE13535);
      default:
        return Colors.white;
    }
  }

  Widget _dottedSeparator() {
    return SizedBox(
      height: 2.h,
      child: LayoutBuilder(
        builder: (context, constraints) {
          const dashWidth = 8.0;
          const dashSpace = 5.0;
          final count = (constraints.maxWidth / (dashWidth + dashSpace))
              .floor();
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

  List<MapEntry<String, List<int>>> _groupRoomDetails() {
    final Map<String, List<int>> grouped = {};
    final key = booking.roomTypeName.trim();
    grouped.putIfAbsent(key, () => []).add(1);
    return grouped.entries.toList();
  }

  @override
  Widget build(BuildContext context) {
    final double containerRadius = 8.r;
    final groupedRooms = _groupRoomDetails();

    return GestureDetector(
      onTap: () {
        pushFast(
          context,
          NewReservationDetailsScreen(
            booking: booking,
            canEditAndDelete: canEditAndDelete,
          ),
          ms: 100,
        );
      },
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFCDDBC2), Color(0xFFFFFFFF)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(containerRadius),
        ),
        child: Container(
          margin: EdgeInsets.all(5.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(5.r),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 5.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  _primaryGuestName,
                                  maxLines: 2,
                                  overflow: TextOverflow.visible,
                                  style: TextStyle(
                                    fontSize: isTablet ? 9.sp : 12.sp,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                              if (booking.overAllBookingDetails?.isVipGuest == true)
                                Padding(
                                  padding: EdgeInsets.only(left: 4.w),
                                  child: Image.asset(
                                    'assets/images/vip.png',
                                    width: isTablet ? 10.w : 14.w,
                                    height: isTablet ? 10.h : 14.h,
                                  ),
                                ),
                            ],
                          ),

                          SizedBox(height: 3.h),
                          Row(
                            children: [
                              RichText(
                                text: TextSpan(
                                  text: 'Booking: #${booking.bookingCode} - ',
                                  style: TextStyle(
                                    fontSize: isTablet ? 7.sp : 10.sp,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFF737373),
                                  ),
                                  children: [
                                    TextSpan(
                                      text: '${booking.priority} ⭐',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    // Status Badge
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 4.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: _getStatusColor(booking.bookingStatus),
                        borderRadius: BorderRadius.circular(3.r),
                      ),
                      child: Text(
                        booking.bookingStatus.isEmpty
                            ? 'No Status'
                            : booking.bookingStatus,
                        style: TextStyle(
                          fontSize: isTablet ? 7.sp : 8.sp,
                          color: _getStatusTextColor(booking.bookingStatus),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    // 3-dot menu
                    GestureDetector(
                      onTap: booking.bookingStatus == 'Cancelled'
                          ? null
                          : onMore,
                      child: Container(
                        padding: EdgeInsets.all(3.w),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(5.r),
                          border: Border.all(color: const Color(0xFFF4F4F6)),
                        ),
                        child: Icon(
                          Icons.more_vert,
                          color: const Color(0xFF9D9D9D),
                          size: isTablet ? 16 : 20,
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 3.h),
                _dottedSeparator(),
                SizedBox(height: 3.h),
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: groupedRooms.length,
                  separatorBuilder: (_, __) => SizedBox(height: 6.h),
                  itemBuilder: (context, idx) {
                    final entry = groupedRooms[idx];
                    final count = entry.value.length;
                    final roomTypeName = entry.key;
                    return Row(
                      children: [
                        Image.asset(
                          'assets/images/roomtype.png',
                          width: isTablet ? 10.w : 13.w,
                          height: isTablet ? 10.h : 20.h,
                        ),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text: '$count x $roomTypeName',
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 11.sp,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.black,
                                      ),
                                    ),
                                    if (booking.allocatedRoom != null &&
                                        booking.allocatedRoom.toString().isNotEmpty && canEditBooking)
                                      TextSpan(
                                        text: ' - ${booking.allocatedRoom}',
                                        style: TextStyle(
                                          fontSize: isTablet ? 8.sp : 11.sp,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.green,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),

                SizedBox(height: 3.h),
                _dottedSeparator(),
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: EdgeInsets.all(6.w),
                                    child: Image.asset(
                                      'assets/images/pin.png',
                                      width: isTablet ? 15 : 18,
                                    ),
                                  ),
                                  SizedBox(width: 2.w),
                                  Text(
                                    'Check In',
                                    style: TextStyle(
                                      color: const Color(0xFF2F8A44),
                                      fontWeight: FontWeight.w700,
                                      fontSize: isTablet ? 7.sp : 10.sp,
                                    ),
                                  ),
                                  SizedBox(width: 4.w),
                                  Text(
                                    _formatCheckInDate(booking.checkInDate),
                                    style: TextStyle(
                                      fontSize: isTablet ? 7.sp : 10.sp,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black,
                                    ),
                                  ),
                                ],
                              ),
                              // Check Out
                              Row(
                                children: [
                                  Container(
                                    padding: EdgeInsets.only(
                                      left: 6.w,
                                      right: 6.w,
                                      top: 3.w,
                                      bottom: 6.w,
                                    ),
                                    child: Image.asset(
                                      'assets/images/check_out.png',
                                      width: isTablet ? 15 : 18,
                                    ),
                                  ),
                                  SizedBox(width: 2.w),
                                  Text(
                                    'Check Out',
                                    style: TextStyle(
                                      color: const Color(0xFFDB5A5A),
                                      fontWeight: FontWeight.w700,
                                      fontSize: isTablet ? 7.sp : 10.sp,
                                    ),
                                  ),
                                  SizedBox(width: 4.w),
                                  Text(
                                    _formatDateShort(booking.checkOutDate),
                                    style: TextStyle(
                                      fontSize: isTablet ? 7.sp : 10.sp,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          ElevatedButton(
                            onPressed: () {
                              pushFast(
                                context,
                                NewReservationDetailsScreen(
                                  booking: booking,
                                  canEditAndDelete: canEditAndDelete,
                                ),
                                ms: 100,
                              );
                            },

                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF75985E),
                              minimumSize: Size(0, 20.h),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4.r),
                              ),
                              padding: EdgeInsets.symmetric(
                                horizontal: 10.w,
                                vertical: 4.h,
                              ),
                            ),
                            child: Text(
                              booking.bookingStatus.toLowerCase() == 'checkedin'
                                  ? 'View & Check-Out'
                                  : booking.bookingStatus.toLowerCase() ==
                                        'reserved'
                                  ? 'View & Check-In'
                                  : 'View',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: isTablet ? 8.sp : 9.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 5.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
