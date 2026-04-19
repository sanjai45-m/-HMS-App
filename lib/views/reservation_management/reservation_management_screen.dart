import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../core/services/toaster_message/toast_service.dart';
import '../../providers/booking/cancel_booking_provider.dart';
import '../../providers/booking/getall_booking_provider.dart';
import '../../providers/booking/new_getall_booking_provider.dart';
import '../../providers/booking/no_show_booking_provider.dart';
import '../../providers/booking/void_booking_provider.dart';
import '../../widgets/reservation/reservation_card.dart';
import '../addreservation/add_reservation_screen.dart';

class ReservationManagementScreen extends StatefulWidget {
  const ReservationManagementScreen({super.key});

  @override
  State<ReservationManagementScreen> createState() =>
      _ReservationManagementScreenState();
}

class _ReservationManagementScreenState
    extends State<ReservationManagementScreen> {
  final int _selectedIndex = 1;
  int _selectedTabIndex = 0;
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  int? _customerId;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadCustomerIdAndFetchBookings();
  }

  Future<void> _loadCustomerIdAndFetchBookings() async {
    // Load customer ID from secure storage
    final customerIdString = await _secureStorage.read(key: 'user_id');
    print('Customer ID String from storage: $customerIdString');

    if (customerIdString != null && customerIdString.isNotEmpty) {
      setState(() {
        _customerId = int.tryParse(customerIdString);
      });
    }

    // Fetch bookings when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final bookingProvider = Provider.of<BookingProvider>(
        context,
        listen: false,
      );
      bookingProvider.fetchAllBookingsWithoutFilter();
    });
  }

  List<dynamic> _getFilteredBookings(
    List<dynamic> allBookings,
    String searchQuery,
  ) {
    // First, filter by search query if it exists
    if (searchQuery.isNotEmpty) {
      allBookings = allBookings.where((booking) {
        final guestName = booking.primaryGuest?.name?.toLowerCase() ?? '';
        final bookingCode = booking.bookingCode?.toLowerCase() ?? '';
        return guestName.contains(searchQuery.toLowerCase()) ||
            bookingCode.contains(searchQuery.toLowerCase());
      }).toList();
    }

    switch (_selectedTabIndex) {
      case 0: // Reservation
        return allBookings.where((booking) {
          return booking.roomDetails.any((room) {
            final status = room.bookingStatus?.toString().toLowerCase() ?? '';
            return status == 'reserved';
          });
        }).toList();
      case 1: // Check-In
        return allBookings.where((booking) {
          final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
          return booking.roomDetails.any((room) {
            final status = room.bookingStatus?.toString().toLowerCase() ?? '';
            final checkInDate =
                room.checkInDate !=
                    null // room.checkInDate is likely a DateTime object
                ? DateFormat('yyyy-MM-dd').format(room.checkInDate!)
                : null;
            return status == 'checkedin' ||
                (status == 'reserved' && checkInDate == today);
          });
        }).toList();
      case 2: // Check-Out
        return allBookings.where((booking) {
          return booking.roomDetails.any((room) {
            final status = room.bookingStatus?.toString().toLowerCase() ?? '';
            return status == 'checkedout';
          });
        }).toList();
      default:
        return allBookings;
    }
  }

  // Get title based on selected tab
  String _getTitle() {
    switch (_selectedTabIndex) {
      case 0:
        return 'Reserved Bookings';
      case 1:
        return "Checked-In Bookings";
      case 2:
        return 'Checked-Out Bookings';
      default:
        return 'Reservations';
    }
  }

  // Refresh bookings
  Future<void> _refreshBookings() async {
    final bookingProvider = Provider.of<BookingProvider>(
      context,
      listen: false,
    );
    await bookingProvider.fetchAllBookingsWithoutFilter();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<BookingProvider>(
      builder: (context, bookingProvider, _) {
        final filteredBookings = _getFilteredBookings(
          bookingProvider.bookings,
          _searchQuery,
        );

        return ResponsiveBuilder(
          builder: (context, sizingInfo) {
            final isTablet =
                sizingInfo.deviceScreenType == DeviceScreenType.tablet;

            return Scaffold(
              backgroundColor: Colors.white,
              appBar: AppBar(
                centerTitle: true,
                elevation: 0,
                backgroundColor: Colors.white,
                leading: IconButton(
                  icon: Icon(
                    Icons.arrow_back_ios_new,
                    color: Colors.black,
                    size: isTablet ? 8.sp : 12.sp,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                title: Text(
                  'Reservation Management',
                  style: TextStyle(
                    fontSize: isTablet ? 10.sp : 15.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
                // actions: [
                //   IconButton(
                //     icon: Icon(
                //       Icons.refresh,
                //       color: Colors.black,
                //       size: isTablet ? 8.sp : 12.sp,
                //     ),
                //     onPressed: _refreshBookings,
                //   ),
                // ],
              ),
              body: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.w,
                      vertical: 10.h,
                    ),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFFDEE7D6), Colors.white],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        // Content
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Search field
                            Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Color(0xFFF6F6F6),
                                      borderRadius: BorderRadius.circular(5.r),
                                    ),
                                    child: TextField(
                                      autofillHints: const [
                                        AutofillHints.name,
                                        AutofillHints.newUsername,
                                      ],
                                      onChanged: (value) {
                                        setState(() {
                                          _searchQuery = value;
                                        });
                                      },
                                      decoration: InputDecoration(
                                        fillColor: Color(0xFFF6F6F6),

                                        hintText:
                                            'Search by Name or Booking ID',
                                        hintStyle: TextStyle(
                                          color: Color(0xFF737373),
                                          fontWeight: FontWeight.w600,
                                          fontSize: isTablet ? 8.sp : 12.sp,
                                        ),
                                        border: InputBorder.none,
                                        contentPadding: EdgeInsets.symmetric(
                                          horizontal: 10.w,
                                          vertical: isTablet ? 12.h : 10.h,
                                        ),
                                        // isDense: true, // isDense can conflict with contentPadding for height control.
                                        // To increase height, it's better to remove isDense and use contentPadding.
                                        // isDense: true,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 5),
                                GestureDetector(
                                  onTap: () {
                                    // Handle calendar tap - e.g., open date picker
                                  },
                                  child: Container(
                                    padding: EdgeInsets.all(
                                      isTablet ? 6.w : 9.w,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Color(0xFF75985E),
                                      borderRadius: BorderRadius.circular(5.r),
                                    ),
                                    child: Image.asset(
                                      'assets/images/calendar.png',
                                      width: isTablet ? 16.w : 20.w,
                                      height: isTablet ? 16.h : 20.h,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 16.h),

                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Today\'s Reservations',
                                        style: TextStyle(
                                          fontSize: isTablet ? 8.sp : 15.sp,
                                          fontWeight: FontWeight.w900,
                                          color: Colors.black,
                                        ),
                                      ),
                                      SizedBox(height: 4.h),
                                      Text(
                                        DateFormat(
                                          'EEEE, MMMM d, y',
                                        ).format(DateTime.now()),
                                        style: TextStyle(
                                          fontSize: isTablet ? 7.sp : 11.sp,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.black54,
                                        ),
                                      ),
                                      SizedBox(height: 16.h),
                                      _SegmentedControl(
                                        isTablet: isTablet,
                                        selectedIndex: _selectedTabIndex,
                                        onTap: (i) => setState(
                                          () => _selectedTabIndex = i,
                                        ),
                                        labels: const [
                                          'Reservation',
                                          'Check-In',
                                          'Check-Out',
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),

                        // Image positioned on the right side
                        Positioned(
                          right: 0, // Position at the right edge
                          top: 60.h, // Align with top
                          bottom: 0, // Stretch to full height
                          left: 220.w,
                          child: IgnorePointer(
                            ignoring: true,
                            child: Container(
                              width: isTablet
                                  ? 120.w
                                  : 100.w, // Adjust width as needed
                              alignment: Alignment.center,
                              child: Image.asset(
                                'assets/images/reservation.png',
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Header with title and count
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 5.h,
                    ),
                    child: Row(
                      children: [
                        Text(
                          _getTitle(),
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 14.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 2.h,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF75985E),
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                          child: Text(
                            filteredBookings.length.toString(),
                            style: TextStyle(
                              fontSize: isTablet ? 7.sp : 10.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Main content area
                  if (bookingProvider.isLoading)
                    const Expanded(
                      child: Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Color(0xFF75985E),
                          ),
                        ),
                      ),
                    )
                  else if (bookingProvider.errorMessage != null)
                    Expanded(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.error_outline,
                              color: Colors.red,
                              size: isTablet ? 40.sp : 50.sp,
                            ),
                            SizedBox(height: 16.h),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 32.w),
                              child: Text(
                                bookingProvider.errorMessage!,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                  color: Colors.red,
                                ),
                              ),
                            ),
                            SizedBox(height: 16.h),
                            ElevatedButton(
                              onPressed: _refreshBookings,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF75985E),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                              ),
                              child: Text(
                                'Try Again',
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else if (filteredBookings.isEmpty)
                    Expanded(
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
                              'No ${_getTitle().toLowerCase()}',
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 14.sp,
                                color: const Color(0xFF737373),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            Text(
                              'No bookings found for this category',
                              style: TextStyle(
                                fontSize: isTablet ? 7.sp : 11.sp,
                                color: const Color(0xFF989898),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: _refreshBookings,
                        backgroundColor: Colors.white,
                        color: const Color(0xFF75985E),
                        child: ListView.separated(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 8.h,
                          ),
                          itemCount: filteredBookings.length,
                          separatorBuilder: (_, __) => SizedBox(height: 10.h),
                          itemBuilder: (context, index) {
                            // final booking = filteredBookings[index];
                            // return ReservationCard(
                            //   isTablet: isTablet,
                            //   booking: booking,
                            //   onMore: () {
                            //     showReservationBottomSheet(context, booking);
                            //   },
                            // );
                          },
                        ),
                      ),
                    ),
                ],
              ),
              floatingActionButton: Builder(
                builder: (ctx) {
                  final sizingInfo = getDeviceType(MediaQuery.of(ctx).size);
                  final isTablet = sizingInfo == DeviceScreenType.tablet;
                  return FloatingActionButton(
                    onPressed: () {
                      Navigator.of(ctx).push(
                        MaterialPageRoute(
                          builder: (_) => const AddReservationScreen(),
                        ),
                      );
                    },
                    backgroundColor: const Color(0xFF75985E),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        isTablet ? 22.r : 28.r,
                      ),
                    ),
                    child: const Icon(Icons.add, color: Colors.white),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  void _showMoreOptions(BuildContext context, dynamic booking) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: Colors.grey.shade300, width: 1),
                  ),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: const Color(0xFF75985E),
                      child: Text(
                        booking.primaryGuest?.name.substring(0, 1) ?? 'G',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            booking.primaryGuest?.name ?? 'Guest',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            'Booking: ${booking.bookingCode}',
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              _buildMenuOption(
                icon: Icons.remove_red_eye_outlined,
                title: 'View Details',
                onTap: () {
                  Navigator.pop(context);
                  // Navigate to details
                },
              ),
              _buildMenuOption(
                icon: Icons.edit_outlined,
                title: 'Edit Booking',
                onTap: () {
                  Navigator.pop(context);
                  // Edit booking
                },
              ),
              SizedBox(height: 8.h),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMenuOption({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.grey.shade700),
      title: Text(
        title,
        style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500),
      ),
      onTap: onTap,
    );
  }
}

class _SegmentedControl extends StatelessWidget {
  final bool isTablet;
  final int selectedIndex;
  final ValueChanged<int> onTap;
  final List<String> labels;
  const _SegmentedControl({
    required this.isTablet,
    required this.selectedIndex,
    required this.onTap,
    required this.labels,
  });

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(10.r);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: borderRadius,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(labels.length, (i) {
          final bool isSelected = i == selectedIndex;
          return GestureDetector(
            onTap: () => onTap(i),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: 12.w,
                vertical: isTablet ? 8.h : 5.h,
              ),
              decoration: BoxDecoration(
                color: isSelected
                    ? (i == 0
                          ? const Color(0xFF34AA65)
                          : const Color(0xFF75985E))
                    : Colors.white,
                borderRadius: BorderRadius.horizontal(
                  left: Radius.circular(i == 0 ? 5.r : 0),
                  right: Radius.circular(i == labels.length - 1 ? 5.r : 0),
                ),
              ),
              child: Text(
                labels[i],
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.w600,
                  fontSize: isTablet ? 8.sp : 10.sp,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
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
              onTap: () {},
            ),
            _buildBottomSheetItem(
              icon: 'assets/images/Cancel_Reservation.png',
              color: Colors.redAccent,
              label: 'Cancel Reservation',
              onTap: () {
                Navigator.pop(context); // Close the bottom sheet first

                // Reset provider states before showing the dialog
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
                  title: "Confirm Cancellation",
                  icon: 'assets/images/Cancel_Reservation.png',
                  iconBackgroundColor: Color(0xFFFFF4F4),
                  description:
                  "Are you sure you want to cancel this reservation? The status will be updated to 'Cancelled,' and all assigned rooms will be released.",
                  reasonLabel: "Reason For Cancellation",
                  confirmButtonText: "Yes, Cancel Reservation",
                  confirmButtonColor: Color(0xFFFF5353),
                  actualBookingId:
                  booking.bookingId,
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
                  actionType: 'cancel', // Specify this is a cancel action
                  onConfirm: () {
                  },
                );
              },
            ),
            _buildBottomSheetItem(
              // Assuming this is correct, or provide path if different
              icon: 'assets/images/check_in.png',
              color: Colors.green,
              label: 'Check - In',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) =>
                        AddReservationScreen(booking: booking),
                  ),
                );
              },
            ),
            // In your reservation_management_screen.dart
            _buildBottomSheetItem(
              icon: 'assets/images/No_Show_Reservation.png',
              color: Colors.grey,
              label: 'No Show Reservation',
              onTap: () {
                Navigator.pop(context); // Close the bottom sheet first

                // Reset provider states before showing the dialog
                Provider.of<CancelBookingProvider>(
                  context,
                  listen: false,
                ).resetState();
                Provider.of<VoidBookingProvider>(
                  context,
                  listen: false,
                ).resetState();
                Provider.of<NoShowBookingProvider>(
                  context,
                  listen: false,
                ).resetState();

                showConfirmationDialog(
                  context: context,
                  title: "Confirm No Show",
                  icon: 'assets/images/No_Show_Reservation.png',
                  iconBackgroundColor: Color(0xFFF5F5F5),
                  description:
                  "Are you sure you want to mark this reservation as 'No Show'? This will release the rooms and cannot be undone.",
                  reasonLabel: "Reason For No Show",
                  confirmButtonText: "Yes, Confirm No Show",
                  confirmButtonColor: Colors.blueGrey,
                  actualBookingId: booking.bookingId,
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
                  actionType: 'noShow', // New action type
                  onConfirm: () {
                    // This will be handled by the dialog now
                  },
                );
              },
            ),
            _buildBottomSheetItem(
              // Assuming this is correct, or provide path if different
              icon: 'assets/images/void_reservation.png',
              color: Colors.orange,
              label: 'Void Reservation',
              onTap: () {
                Navigator.pop(context); // Close the bottom sheet first

                // Reset provider states before showing the dialog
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
                  onConfirm: () {},
                  actualBookingId: booking.bookingId,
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

void showConfirmationDialog({
  required BuildContext context,
  required String title,
  required String icon,
  required Color iconBackgroundColor,
  required String description,
  required String reasonLabel,
  required String confirmButtonText,
  required Color confirmButtonColor,
  required VoidCallback onConfirm,
  required String checkInDate,
  required String checkOutDate,
  required String bookingId,
  required int actualBookingId,
  required String actionType,
}) {
  final width = MediaQuery.of(context).size.width;
  final height = MediaQuery.of(context).size.height;

  final isTablet = width > 600;
  TextEditingController reasonController = TextEditingController();

  showDialog(
    context: context,
    barrierDismissible: true,
    builder: (context) {
      return Consumer3<CancelBookingProvider, VoidBookingProvider, NoShowBookingProvider>(builder: (context, cancelProvider, voidProvider, noShowProvider, _) {

          final isLoading = actionType == 'cancel'
              ? cancelProvider.isLoading
              : actionType == 'void'
              ? voidProvider.isLoading
              : noShowProvider.isLoading;
          final errorMessage = actionType == 'cancel'
              ? cancelProvider.errorMessage
              : actionType == 'void'
              ? voidProvider.errorMessage
              : noShowProvider.errorMessage;
          final successMessage = actionType == 'cancel'
              ? cancelProvider.successMessage
              : actionType == 'void'
              ? voidProvider.successMessage
              : noShowProvider.successMessage;

          String getLoadingText() {
            return actionType == 'cancel'
                ? 'Cancelling reservation...'
                : actionType == 'void'
                ? 'Voiding reservation...'
                : 'Marking as No Show...';
          }

          return AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            insetPadding: EdgeInsets.symmetric(horizontal: width * 0.05),
            contentPadding: EdgeInsets.all(width * 0.04),
            titlePadding: EdgeInsets.only(
              top: height * 0.015,
              left: width * 0.04,
              right: width * 0.02,
            ),
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: iconBackgroundColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Image.asset(icon, height: 20, width: 20),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                if (!isLoading)
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.close, color: Colors.black54),
                    ),
                  ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isLoading)
                    Column(
                      children: [
                        SizedBox(height: height * 0.02),
                        Center(
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                              confirmButtonColor,
                            ),
                          ),
                        ),
                        SizedBox(height: height * 0.02),
                        Text(
                          getLoadingText(),
                          style: TextStyle(fontSize: 14, color: Colors.black87),
                        ),
                        SizedBox(height: height * 0.02),
                      ],
                    )
                  else if (errorMessage != null)
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(height: height * 0.02),
                        Icon(Icons.error_outline, color: Colors.red, size: 40),
                        SizedBox(height: height * 0.01),
                        Text(
                          errorMessage!,
                          style: TextStyle(fontSize: 14, color: Colors.red),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: height * 0.02),
                      ],
                    )
                  else if (successMessage != null)
                    Column(
                      children: [
                        SizedBox(height: height * 0.02),
                        Icon(Icons.check_circle, color: Colors.green, size: 40),
                        SizedBox(height: height * 0.01),
                        Text(
                          successMessage!,
                          style: TextStyle(fontSize: 14, color: Colors.green),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: height * 0.02),
                      ],
                    )
                  else
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          description,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.black87,
                            height: 1.4,
                          ),
                        ),
                        SizedBox(height: height * 0.02),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 30,
                            vertical: 18,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _dateInfo(
                                isTablet,
                                'assets/images/pin.png',
                                "Check-in",
                                checkInDate,
                              ),
                              _dateInfo(
                                isTablet,
                                'assets/images/check_out.png',
                                "Check-out",
                                checkOutDate,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: height * 0.02),
                        const Text(
                          "Booking ID",
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFFF8EC), Color(0xFFFFFFFF)],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text.rich(
                            TextSpan(
                              children: [
                                const TextSpan(
                                  text: "Confirmation #: ",
                                  style: TextStyle(
                                    color: Colors.black87,
                                    fontSize: 13,
                                  ),
                                ),
                                TextSpan(
                                  text: bookingId,
                                  style: TextStyle(
                                    color: Colors.orange,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: height * 0.02),

                        // Reason Field
                        Text(
                          reasonLabel,
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: reasonController,
                          decoration: InputDecoration(
                            hintText: "Enter the Reason",
                            hintStyle: TextStyle(color: Color(0xFF4F4F4F),fontSize: 12.sp),
                            filled: true,
                            fillColor: Colors.white,
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(
                                color: Colors.grey.shade300,
                                width: 1.2,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(
                                color: Colors.grey.shade500,
                                width: 1.5,
                              ),
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(
                                color: Colors.grey.shade300,
                              ),
                            ),
                            contentPadding: EdgeInsets.symmetric(
                              vertical: height * 0.012,
                              horizontal: width * 0.03,
                            ),
                          ),
                          maxLines: 3,
                        ),
                        SizedBox(height: height * 0.015),

                        // Warning text
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF6F6),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            "This action cannot be undone.",
                            style: TextStyle(
                              color: Colors.red,
                              fontSize: 10,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                        SizedBox(height: height * 0.02),
                      ],
                    ),

                  // Buttons - Only show if not loading and no success/error message
                  if (!isLoading &&
                      errorMessage == null &&
                      successMessage == null)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            padding: EdgeInsets.symmetric(
                              vertical: height * 0.012,
                            ),
                            side: const BorderSide(color: Color(0xFFE4E4E4)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text(
                            actionType == 'cancel'
                                ? "No, Keep Reservation"
                                : actionType == 'void'
                                ? "No, Keep Reservation"
                                : "No, Don't Mark as No Show",
                            style: TextStyle(
                              color: Colors.black87,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        SizedBox(height: height * 0.01),

                        ElevatedButton(
                          onPressed: () async {
                            if (reasonController.text.trim().isEmpty) {
                              ToastService.showError(context, "Please enter a reason");
                              return;
                            }

                            bool success;
                            if (actionType == 'cancel') {
                              success = await cancelProvider.cancelBooking(
                                bookRoomMapId: actualBookingId,
                                reason: reasonController.text.trim(),
                              );
                            } else if (actionType == 'void') {
                              success = await voidProvider.voidBooking(
                                bookRoomMapId: actualBookingId,
                                reason: reasonController.text.trim(),
                              );
                            } else if (actionType == 'noShow') {
                              success = await noShowProvider.markAsNoShow(
                                bookingIds: [actualBookingId],
                                reason: reasonController.text.trim(),
                              );
                            } else {
                              success = false;
                            }

                            if (success) {
                              final bookingProvider = Provider.of<RoomSeparatedBookingProvider>(context, listen: false,);
                              await bookingProvider.fetchBookings();
                              Navigator.pop(context);
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: confirmButtonColor,
                            padding: EdgeInsets.symmetric(
                              vertical: height * 0.014,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text(
                            confirmButtonText,
                            style: TextStyle(color: Colors.white, fontSize: 12),
                          ),
                        ),
                      ],
                    )
                  else if (successMessage != null || errorMessage != null)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: successMessage != null
                                ? Colors.green
                                : Colors.red,
                            padding: EdgeInsets.symmetric(
                              vertical: height * 0.018,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text(
                            'Close',
                            style: TextStyle(color: Colors.white, fontSize: 14),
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

Widget _dateInfo(bool isTablet, String imagePath, String title, String date) {
  return Row(
    children: [
      Image.asset(
        imagePath,
        width: isTablet ? 12.sp : 20,
        height: isTablet ? 12.sp : 20,
      ),
      SizedBox(width: isTablet ? 4.w : 6.sp),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: isTablet ? 7.sp : 11.sp,
              color: Colors.black54,
            ),
          ),
          Text(
            date,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: isTablet ? 8.sp : 10.sp,
            ),
          ),
        ],
      ),
    ],
  );
}
