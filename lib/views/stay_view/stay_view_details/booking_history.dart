import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../models/stay_view/stay_view_model.dart';
import '../../../providers/stay_view/stay_view_pastbookings_provider.dart';

class BookingHistoryList extends StatefulWidget {
  final RoomDetail room;
  final RoomType roomType;
  final DateTime selectedDate;

  BookingHistoryList({super.key, required this.room, required this.roomType,required this.selectedDate});

  @override
  State<BookingHistoryList> createState() => _BookingHistoryListState();
}

class _BookingHistoryListState extends State<BookingHistoryList> {
  final currency = NumberFormat.currency(symbol: '₹', decimalDigits: 2);
  final ScrollController _scrollController = ScrollController();
  bool _isFetchingMore = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<PastReservationByRoomPaginationProvider>();
      provider.reset();
      provider.setFilters(
        bookingDate: DateFormat('yyyy-MM-dd').format(widget.selectedDate),
        roomId: widget.room.roomId,
      );

      provider.fetchPastReservations();
    });

    _scrollController.addListener(() async {
      final provider =
      context.read<PastReservationByRoomPaginationProvider>();

      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200 &&
          !_isFetchingMore &&
          !provider.isLoading &&
          provider.hasMore) {

        _isFetchingMore = true;

        await provider.fetchPastReservations(loadMore: true);

        _isFetchingMore = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isTablet = ScreenUtil().screenWidth > 600;

    return Consumer<PastReservationByRoomPaginationProvider>(
      builder: (context, provider, _) {

        if (provider.isLoading &&
            provider.pastReservations.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (provider.errorMessage != null &&
            provider.pastReservations.isEmpty) {
          return Center(
            child: Text(
              provider.errorMessage!,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 13.sp,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          );
        }

        if (provider.pastReservations.isEmpty) {
          return Center(
            child: Text(
              'No booking history available',
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 13.sp,
                color: Colors.grey[600],
              ),
            ),
          );
        }


        final pastBookings = provider.pastReservations;

        return ListView.separated(
          controller: _scrollController,
          padding: EdgeInsets.symmetric(
            horizontal: 12.w,
            vertical: isTablet ? 8.h : 12.h,
          ),
          itemCount: pastBookings.length +
              (provider.hasMore ? 1 : 0),
          separatorBuilder: (_, __) => SizedBox(height: 6.h),
          itemBuilder: (context, index) {
            if (index >= pastBookings.length) {
              return Padding(
                padding: EdgeInsets.symmetric(vertical: 12.h),
                child: const Center(
                  child: CircularProgressIndicator(),
                ),
              );
            }

            final booking = pastBookings[index];
            final rawName =
                booking.customerDetailDto.customerName;

            final customerName = rawName.trim().isNotEmpty
                ? rawName.trim()
                : 'Guest';

            final initials = _getInitials(customerName);

            final checkIn = booking.checkInDate;
            final checkOut = booking.checkOutDate;

            String dates;
            if (checkIn != null && checkOut != null) {
              if (checkIn.month == checkOut.month &&
                  checkIn.year == checkOut.year) {
                dates =
                '${DateFormat('d').format(checkIn)}–${DateFormat('d MMM yyyy').format(checkOut)}';
              } else {
                dates =
                '${DateFormat('d MMM yyyy').format(checkIn)} - ${DateFormat('d MMM yyyy').format(checkOut)}';
              }
            } else {
              dates = 'Past Booking';
            }

            final amount = booking.grandTotal;
            final source =
            booking.overAllBookingDetails.source.isNotEmpty
                ? booking.overAllBookingDetails.source
                : 'Previous Stay';

            return Container(
              padding: EdgeInsets.symmetric(
                horizontal: 12.w,
                vertical: isTablet ? 8.h : 10.h,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Row(
                children: [
                  Container(
                    width: isTablet ? 25.w : 44.w,
                    height: isTablet ? 25.h : 44.w,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFECEF),
                      borderRadius:
                      BorderRadius.circular(isTablet ? 4.r : 12.r),
                    ),
                    child: Center(
                      child: Text(
                        initials,
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 14.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFFD94B4B),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Text(
                          customerName,
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 12.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          dates,
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 10.sp,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.end,
                    children: [
                      Row(
                        children: [
                          Text(
                            currency.format(amount),
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 12.sp,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Image.asset(
                            'assets/images/checks.png',
                            width: isTablet ? 12.w : 18.w,
                          ),
                        ],
                      ),
                      SizedBox(height: 6.h),
                      Text(
                        source,
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 10.sp,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }


  String _getInitials(String name) {
    final clean = name.trim();
    if (clean.isEmpty) return 'G';

    final parts = clean.split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList();

    try {
      if (parts.length >= 2) {
        return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
      } else {
        return parts[0][0].toUpperCase();
      }
    } catch (e) {
      return 'G';
    }
  }
}
