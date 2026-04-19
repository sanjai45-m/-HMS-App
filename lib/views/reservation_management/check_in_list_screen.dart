import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hms_backoffice/views/reservation_management/reservation_management_screen.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../providers/booking/cancel_booking_provider.dart';
import '../../providers/booking/getall_booking_provider.dart';
import '../../providers/booking/void_booking_provider.dart';
import 'reservation_details_screen.dart';

class CheckInListScreen extends StatefulWidget {
  const CheckInListScreen({super.key});

  @override
  State<CheckInListScreen> createState() => _CheckInListScreenState();
}

class _CheckInListScreenState extends State<CheckInListScreen> {
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  String _searchQuery = '';
  int? _customerId;
  DateTime _selectedDate = DateTime.now();
  bool _isDateFilterApplied = false;

  @override
  void initState() {
    super.initState();
    _loadCustomerAndFetchBookings();
  }

  Future<void> _loadCustomerAndFetchBookings() async {
    final idString = await _secureStorage.read(key: 'user_id');
    if (idString != null && idString.isNotEmpty) {
      _customerId = int.tryParse(idString);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<BookingProvider>(
        context,
        listen: false,
      ).fetchAllBookingsWithoutFilter();
    });
  }

  Future<void> _refresh() async {
    await Provider.of<BookingProvider>(
      context,
      listen: false,
    ).fetchAllBookingsWithoutFilter();
  }

  List<dynamic> _filterReserved(List<dynamic> bookings) {
    return bookings.where((b) {
      final isCheckedIn =
          (b.bookingStatus?.toString().toLowerCase() ?? '') == 'checkedin';
      if (!_isDateFilterApplied) {
        return isCheckedIn;
      }

      final hasMatchingCheckinDate = b.roomDetails.any((room) {
        if (room.checkInDate == null) return false;

        final checkinDate = DateTime(
          room.checkInDate!.year,
          room.checkInDate!.month,
          room.checkInDate!.day,
        );
        final selectedDate = DateTime(
          _selectedDate.year,
          _selectedDate.month,
          _selectedDate.day,
        );

        return checkinDate.isAtSameMomentAs(selectedDate);
      });

      return isCheckedIn && hasMatchingCheckinDate;
    }).toList();
  }

  void _showDatePickerBottomSheet(BuildContext context) {
    DateTime tempDate = _selectedDate;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setStateModal) {
            final TextEditingController dateController = TextEditingController(
              text: DateFormat('MMMM dd, yyyy').format(tempDate),
            );
            return Padding(
              padding: EdgeInsets.only(
                top: 20.h,
                left: 20.w,
                right: 20.w,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20.h,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Image.asset(
                            "assets/images/filter.png",
                            height: 18.h,
                            width: 18.w,
                          ),
                          SizedBox(width: 5.w),
                          const Text(
                            'Filter',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.black54),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: () async {
                      final DateTime? picked = await showDatePicker(
                        context: context,
                        initialDate: tempDate,
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2101),
                      );
                      if (picked != null && picked != tempDate) {
                        setStateModal(() {
                          tempDate = picked;
                          dateController.text = DateFormat(
                            'dd MMM yyyy',
                          ).format(tempDate);
                        });
                      }
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Select Date",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Colors.black45,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.calendar_today_outlined,
                                size: 18,
                                color: Color(0xFF75985E),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  dateController.text.isEmpty
                                      ? 'Select Date'
                                      : dateController.text,
                                  style: TextStyle(
                                    color: dateController.text.isEmpty
                                        ? Colors.grey
                                        : Colors.black,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 16.h),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF75985E),
                        padding: EdgeInsets.symmetric(vertical: 4.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                      ),
                      child: Text(
                        'Apply Filter',
                        style: TextStyle(fontSize: 12.sp, color: Colors.white),
                      ),
                      onPressed: () {
                        FocusScope.of(context).unfocus();
                        setState(() {
                          _selectedDate = tempDate;
                          _isDateFilterApplied = true;
                        });
                        Navigator.pop(context);
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<BookingProvider>(
      builder: (context, provider, _) {
        final all = provider.bookings;
        final filtered = _filterReserved(
          all.where((b) {
            final room = b.roomDetails.isNotEmpty
                ? b.roomDetails.first.roomNo?.toLowerCase() ?? ''
                : '';
            final guest = b.primaryGuest?.name?.toLowerCase() ?? '';
            final code = b.bookingCode?.toLowerCase() ?? '';
            return guest.contains(_searchQuery.toLowerCase()) ||
                room.contains(_searchQuery.toLowerCase()) ||
                code.contains(_searchQuery.toLowerCase());
          }).toList(),
        );

        return GestureDetector(
          onTap: () {
            FocusScope.of(context).unfocus();
          },
          behavior: HitTestBehavior.translucent,
          child: ResponsiveBuilder(
            builder: (context, sizing) {
              final isTablet =
                  sizing.deviceScreenType == DeviceScreenType.tablet;
              return Scaffold(
                backgroundColor: Colors.white,
                appBar: PreferredSize(
                  preferredSize: Size.fromHeight(kToolbarHeight),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF75985E), Color(0xFF567A3F)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          spreadRadius: 1,
                          blurRadius: 3,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                    child: AppBar(
                      backgroundColor: Colors.transparent,
                      elevation: 0,
                      leading: IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: Image.asset(
                          'assets/images/white_back_button.png',
                          width: 28.w,
                          height: 28.h,
                        ),
                      ),
                      centerTitle: true,
                      title: Text(
                        'Check-In List',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
                body: Column(
                  children: [
                    _buildHeader(isTablet),
                    _buildCountHeader(
                      isTablet,
                      filtered.length,
                      "Check-In List",
                    ),
                    if (provider.isLoading)
                      const Expanded(
                        child: Center(
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Color(0xFF75985E),
                            ),
                          ),
                        ),
                      )
                    else if (filtered.isEmpty)
                      _emptyState(isTablet, "No Check-In List found")
                    else
                      Expanded(
                        child: RefreshIndicator(
                          onRefresh: _refresh,
                          child: ListView.separated(
                            padding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 8.h,
                            ),
                            itemCount: filtered.length,
                            separatorBuilder: (_, __) => SizedBox(height: 8.h),
                            itemBuilder: (_, i) {
                              // final booking = filtered[i];
                              // return ReservationCard(
                              //   isTablet: isTablet,
                              //   booking: booking,
                              //   onMore: () => showReservationBottomSheet(
                              //     context,
                              //     booking,
                              //   ),
                              // );
                            },
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildHeader(bool isTablet) => Container(
    width: double.infinity,
    padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 6.h),
    decoration: const BoxDecoration(),
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: isTablet ? 36.h : 32.h,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF6F6F6),
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                    child: TextField(
                      onChanged: (v) => setState(() => _searchQuery = v),
                      decoration: InputDecoration(
                        isCollapsed: true,
                        fillColor: const Color(0xFFF6F6F6),
                        hintText: 'Search by Name or Booking ID',
                        hintStyle: TextStyle(
                          color: const Color(0xFF737373),
                          fontWeight: FontWeight.w600,
                          fontSize: isTablet ? 8.sp : 11.sp,
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 10.w,
                          vertical: isTablet ? 8.h : 6.h,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 5.w),
                GestureDetector(
                  onTap: () {
                    FocusScope.of(context).unfocus(); // Dismiss keyboard
                    _showDatePickerBottomSheet(context);
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: isTablet ? 6.w : 7.w,
                      vertical: isTablet ? 4.h : 7.h,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF75985E),
                      borderRadius: BorderRadius.circular(5.r),
                    ),
                    child: Image.asset(
                      'assets/images/calendar.png',
                      width: isTablet ? 15.w : 17.w,
                      height: isTablet ? 15.h : 17.h,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),

            // SizedBox(height: 8.h),
            // // Show selected date
            // Row(
            //   children: [
            //     Text(
            //       'Showing checkins for: ',
            //       style: TextStyle(
            //         fontSize: isTablet ? 7.sp : 11.sp,
            //         color: Colors.black54,
            //         fontWeight: FontWeight.w500,
            //       ),
            //     ),
            //     Text(
            //       DateFormat('MMM dd, yyyy').format(_selectedDate),
            //       style: TextStyle(
            //         fontSize: isTablet ? 7.sp : 11.sp,
            //         color: const Color(0xFF75985E),
            //         fontWeight: FontWeight.w600,
            //       ),
            //     ),
            //     if (_selectedDate.day != DateTime.now().day ||
            //         _selectedDate.month != DateTime.now().month ||
            //         _selectedDate.year != DateTime.now().year)
            //       Padding(
            //         padding: EdgeInsets.only(left: 8.w),
            //         child: GestureDetector(
            //           onTap: () {
            //             setState(() {
            //               _selectedDate = DateTime.now();
            //             });
            //           },
            //           child: Container(
            //             padding: EdgeInsets.symmetric(
            //               horizontal: 8.w,
            //               vertical: 4.h,
            //             ),
            //             decoration: BoxDecoration(
            //               color: const Color(0xFF75985E),
            //               borderRadius: BorderRadius.circular(4.r),
            //             ),
            //             child: Text(
            //               'Today',
            //               style: TextStyle(
            //                 fontSize: isTablet ? 6.sp : 10.sp,
            //                 color: Colors.white,
            //                 fontWeight: FontWeight.w500,
            //               ),
            //             ),
            //           ),
            //         ),
            //       ),
            //   ],
            // ),
          ],
        ),
      ],
    ),
  );

  Widget _buildCountHeader(bool isTablet, int count, String title) => Padding(
    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 5.h),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 12.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(width: 8.w),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
              decoration: BoxDecoration(
                color: const Color(0xFF75985E),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Text(
                count.toString(),
                style: TextStyle(
                  fontSize: isTablet ? 7.sp : 10.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
            if (_isDateFilterApplied) const Spacer(),
            if (_isDateFilterApplied)
              GestureDetector(
                onTap: () {
                  setState(() {
                    _isDateFilterApplied = false;
                    _selectedDate = DateTime.now(); // Reset to today
                  });
                },
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 5.h,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(5.r),
                  ),
                  child: Text(
                    'Clear Filter',
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 11.sp,
                      color: Colors.red,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
          ],
        ),
        Text(
          DateFormat('EEEE, MMMM d, y').format(_selectedDate),
          style: TextStyle(
            fontSize: isTablet ? 7.sp : 11.sp,
            fontWeight: FontWeight.w500,
            color: Colors.black54,
          ),
        ),
      ],
    ),
  );

  Widget _emptyState(bool isTablet, String message) => Expanded(
    child: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.hotel_outlined,
            color: const Color(0xFF9D9D9D),
            size: isTablet ? 50.sp : 70.sp,
          ),
          SizedBox(height: 16.h),
          Text(
            message,
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 14.sp,
              color: const Color(0xFF737373),
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'No bookings found for ${DateFormat('MMM dd, yyyy').format(_selectedDate)}',
            style: TextStyle(
              fontSize: isTablet ? 7.sp : 11.sp,
              color: const Color(0xFF989898),
            ),
          ),
        ],
      ),
    ),
  );
}

void showReservationBottomSheet(BuildContext context, dynamic booking) {
  showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    backgroundColor: Colors.white.withOpacity(0.96),
    builder: (context) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildBottomSheetItem(
              icon: 'assets/images/view_reservation.png',
              color: Colors.blueAccent,
              label: 'View Reservation',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        ReservationDetailsScreen(booking: booking),
                  ),
                );
              },
            ),
            // _buildBottomSheetItem(
            //   icon: 'assets/images/Cancel_Reservation.png',
            //   color: Colors.redAccent,
            //   label: 'Cancel Reservation',
            //   onTap: () {
            //     Navigator.pop(context); // Close the bottom sheet first
            //
            //     // Reset provider states before showing the dialog
            //     Provider.of<CancelBookingProvider>(
            //       context,
            //       listen: false,
            //     ).resetState();
            //     Provider.of<VoidBookingProvider>(
            //       context,
            //       listen: false,
            //     ).resetState();
            //
            //     showConfirmationDialog(
            //       context: context,
            //       title: "Confirm Cancellation",
            //       icon: 'assets/images/Cancel_Reservation.png',
            //       iconBackgroundColor: Color(0xFFFFF4F4),
            //       description:
            //           "Are you sure you want to cancel this reservation? The status will be updated to 'Cancelled,' and all assigned rooms will be released.",
            //       reasonLabel: "Reason For Cancellation",
            //       confirmButtonText: "Yes, Cancel Reservation",
            //       confirmButtonColor: Color(0xFFFF5353),
            //       actualBookingId:
            //           booking.bookingId, // Pass the actual booking ID here
            //       checkInDate: booking.roomDetails.first.checkInDate != null
            //           ? DateFormat(
            //               'MMM dd, yyyy',
            //             ).format(booking.roomDetails.first.checkInDate!)
            //           : "N/A",
            //       checkOutDate: booking.roomDetails.first.checkOutDate != null
            //           ? DateFormat(
            //               'MMM dd, yyyy',
            //             ).format(booking.roomDetails.first.checkOutDate!)
            //           : "N/A",
            //       bookingId: booking.bookingCode ?? "N/A",
            //       actionType: 'cancel', // Specify this is a cancel action
            //       onConfirm: () {
            //         // This will be handled by the dialog now
            //       },
            //     );
            //   },
            // ),
            // _buildBottomSheetItem(
            //   // Assuming this is correct, or provide path if different
            //   icon: 'assets/images/check_in.png',
            //   color: Colors.green,
            //   label: 'Check - In',
            //   onTap: () {
            //     Navigator.of(context).push(
            //       MaterialPageRoute(
            //         builder: (context) =>
            //             AddReservationScreen(booking: booking),
            //       ),
            //     );
            //   },
            // ),
            // // In your reservation_management_screen.dart
            // _buildBottomSheetItem(
            //   icon: 'assets/images/No_Show_Reservation.png',
            //   color: Colors.grey,
            //   label: 'No Show Reservation',
            //   onTap: () {
            //     Navigator.pop(context); // Close the bottom sheet first
            //
            //     // Reset provider states before showing the dialog
            //     Provider.of<CancelBookingProvider>(
            //       context,
            //       listen: false,
            //     ).resetState();
            //     Provider.of<VoidBookingProvider>(
            //       context,
            //       listen: false,
            //     ).resetState();
            //     Provider.of<NoShowBookingProvider>(
            //       context,
            //       listen: false,
            //     ).resetState();
            //
            //     showConfirmationDialog(
            //       context: context,
            //       title: "Confirm No Show",
            //       icon: 'assets/images/No_Show_Reservation.png',
            //       iconBackgroundColor: Color(0xFFF5F5F5),
            //       description:
            //           "Are you sure you want to mark this reservation as 'No Show'? This will release the rooms and cannot be undone.",
            //       reasonLabel: "Reason For No Show",
            //       confirmButtonText: "Yes, Confirm No Show",
            //       confirmButtonColor: Colors.blueGrey,
            //       actualBookingId: booking.bookingId,
            //       checkInDate: booking.roomDetails.first.checkInDate != null
            //           ? DateFormat(
            //               'MMM dd, yyyy',
            //             ).format(booking.roomDetails.first.checkInDate!)
            //           : "N/A",
            //       checkOutDate: booking.roomDetails.first.checkOutDate != null
            //           ? DateFormat(
            //               'MMM dd, yyyy',
            //             ).format(booking.roomDetails.first.checkOutDate!)
            //           : "N/A",
            //       bookingId: booking.bookingCode ?? "N/A",
            //       actionType: 'noShow', // New action type
            //       onConfirm: () {
            //         // This will be handled by the dialog now
            //       },
            //     );
            //   },
            // ),
            _buildBottomSheetItem(
              // Assuming this is correct, or provide path if different
              icon: 'assets/images/void_reservation.png',
              color: Colors.orange,
              label: 'Void Reservation',
              onTap: () {
                Navigator.pop(context);
                Provider.of<CancelBookingProvider>(
                  context,
                  listen: false,
                ).resetState();
                Provider.of<VoidBookingProvider>(
                  context,
                  listen: false,
                ).resetState();
                showConfirmationDialog(
                  context: context,
                  title: "Confirm Void",
                  icon: 'assets/images/void_reservation.png',
                  iconBackgroundColor: Color(0xFFFFF8EC),
                  description:
                      "Are you sure you want to void this reservation? This action is permanent and will remove the booking from active records.",
                  reasonLabel: "Reason For Void",
                  confirmButtonText: "Yes, Void Reservation",
                  confirmButtonColor: Colors.orange,
                  onConfirm: () {
                    // This will be handled by the dialog now
                  },
                  actualBookingId:
                      booking.bookingId, // Pass the actual booking ID here
                  checkInDate: booking.roomDetails.first.checkInDate != null
                      ? DateFormat(
                          'MMM dd, yyyy',
                        ).format(booking.roomDetails.first.checkInDate!)
                      : "N/A",
                  checkOutDate: booking.roomDetails.first.checkOutDate != null
                      ? DateFormat(
                          'MMM dd, yyyy',
                        ).format(booking.roomDetails.first.checkOutDate!)
                      : "N/A",
                  bookingId: booking.bookingCode ?? "N/A",
                  actionType: 'void', // Specify this is a void action
                );
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      );
    },
  );
}

Widget _buildBottomSheetItem({
  required String icon,
  required String label,
  required VoidCallback onTap,
  required Color color,
}) {
  return InkWell(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          Image.asset(
            icon,
            color: color,
            width: 24, // Adjust size as needed
            height: 24, // Adjust size as needed
          ),
          const SizedBox(width: 12),
          Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    ),
  );
}
